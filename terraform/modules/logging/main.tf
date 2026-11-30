# =============================================================================
# Module: logging
# =============================================================================
# Logging account : KMS key + S3 bucket that stores every CloudTrail log
# Management acct : the organization trail (an org trail can only be created
#                   from the management account or a CloudTrail delegated admin)
#
# Why a separate account: an attacker who owns a workload account has no
# credentials, role or policy path into this bucket.
#
# Immutability is enforced by the BUCKET POLICY (explicit deny on object
# deletion for every principal, including the logging account's own admins)
# plus versioning. It is not an SCP. For regulatory-grade WORM you would add
# S3 Object Lock - see docs/07-scale-tradeoffs.md.
# =============================================================================

locals {
  trail_name  = "${var.name_prefix}-org-trail"
  trail_arn   = "arn:aws:cloudtrail:${var.aws_region}:${var.management_account_id}:trail/${local.trail_name}"
  bucket_name = "${var.name_prefix}-org-cloudtrail-${var.logging_account_id}"
}

# -----------------------------------------------------------------------------
# KMS key (Logging account)
# -----------------------------------------------------------------------------

resource "aws_kms_key" "cloudtrail" {
  provider = aws.logging

  description             = "Encrypts the organization CloudTrail logs"
  enable_key_rotation     = true
  deletion_window_in_days = 7

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnableLoggingAccountAdministration"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${var.logging_account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "AllowCloudTrailToEncryptLogs"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "kms:GenerateDataKey*"
        Resource  = "*"
        Condition = {
          StringEquals = {
            "aws:SourceArn" = local.trail_arn
          }
          StringLike = {
            "kms:EncryptionContext:aws:cloudtrail:arn" = "arn:aws:cloudtrail:*:${var.management_account_id}:trail/*"
          }
        }
      },
      {
        Sid       = "AllowCloudTrailToDescribeKey"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "kms:DescribeKey"
        Resource  = "*"
      },
      {
        Sid       = "AllowManagementAccountToManageTrailEncryption"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${var.management_account_id}:root" }
        Action = [
          "kms:DescribeKey",
          "kms:GenerateDataKey*",
          "kms:Decrypt",
        ]
        Resource = "*"
      },
    ]
  })
}

resource "aws_kms_alias" "cloudtrail" {
  provider = aws.logging

  name          = "alias/${var.name_prefix}-cloudtrail"
  target_key_id = aws_kms_key.cloudtrail.key_id
}

# -----------------------------------------------------------------------------
# Log bucket (Logging account)
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "logs" {
  provider = aws.logging

  bucket        = local.bucket_name
  force_destroy = var.allow_log_deletion
}

resource "aws_s3_bucket_ownership_controls" "logs" {
  provider = aws.logging

  bucket = aws_s3_bucket.logs.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "logs" {
  provider = aws.logging

  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "logs" {
  provider = aws.logging

  bucket = aws_s3_bucket.logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  provider = aws.logging

  bucket = aws_s3_bucket.logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.cloudtrail.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  provider = aws.logging

  bucket = aws_s3_bucket.logs.id

  rule {
    id     = "expire-old-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = var.log_retention_days
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.logs]
}

locals {
  delete_deny_statement = var.allow_log_deletion ? [] : [
    {
      Sid       = "DenyLogDeletion"
      Effect    = "Deny"
      Principal = "*"
      Action = [
        "s3:DeleteObject",
        "s3:DeleteObjectVersion",
      ]
      Resource = "${aws_s3_bucket.logs.arn}/*"
    }
  ]
}

resource "aws_s3_bucket_policy" "logs" {
  provider = aws.logging

  bucket = aws_s3_bucket.logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Sid       = "DenyInsecureTransport"
          Effect    = "Deny"
          Principal = "*"
          Action    = "s3:*"
          Resource = [
            aws_s3_bucket.logs.arn,
            "${aws_s3_bucket.logs.arn}/*",
          ]
          Condition = {
            Bool = { "aws:SecureTransport" = "false" }
          }
        },
        {
          Sid       = "AWSCloudTrailAclCheck"
          Effect    = "Allow"
          Principal = { Service = "cloudtrail.amazonaws.com" }
          Action    = "s3:GetBucketAcl"
          Resource  = aws_s3_bucket.logs.arn
          Condition = {
            StringEquals = { "aws:SourceArn" = local.trail_arn }
          }
        },
        {
          Sid       = "AWSCloudTrailWrite"
          Effect    = "Allow"
          Principal = { Service = "cloudtrail.amazonaws.com" }
          Action    = "s3:PutObject"
          Resource = [
            "${aws_s3_bucket.logs.arn}/AWSLogs/${var.management_account_id}/*",
            "${aws_s3_bucket.logs.arn}/AWSLogs/${var.organization_id}/*",
          ]
          Condition = {
            StringEquals = {
              "s3:x-amz-acl"  = "bucket-owner-full-control"
              "aws:SourceArn" = local.trail_arn
            }
          }
        },
      ],
      local.delete_deny_statement
    )
  })

  depends_on = [
    aws_s3_bucket_public_access_block.logs,
    aws_s3_bucket_ownership_controls.logs,
  ]
}

# -----------------------------------------------------------------------------
# Organization trail (Management account)
# -----------------------------------------------------------------------------
# Management events only. S3/Lambda data events are deliberately NOT enabled:
# they are high-volume and billed per event.

resource "aws_cloudtrail" "org" {
  provider = aws.management

  name                          = local.trail_name
  s3_bucket_name                = aws_s3_bucket.logs.id
  is_organization_trail         = true
  is_multi_region_trail         = true
  include_global_service_events = true
  enable_log_file_validation    = true
  kms_key_id                    = aws_kms_key.cloudtrail.arn

  depends_on = [
    aws_s3_bucket_policy.logs,
    aws_kms_key.cloudtrail,
  ]
}
