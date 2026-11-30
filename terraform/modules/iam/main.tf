# =============================================================================
# Module: iam  (deploys into the Workload account)
# =============================================================================
# 1. Permission boundary  - the maximum any workload role can ever do
# 2. SecurityAccountReadRole - read-only role the Security account may assume,
#    only with MFA, only from inside this organization, 1-hour sessions
# 3. DemoWorkloadRole - deliberately holds AdministratorAccess so the boundary
#    can be PROVEN: the role is admin on paper, but IAM and Organizations
#    writes are still denied (see docs/09-security-validation.md)
#
# No IAM users and no access keys are created anywhere in this project.
# =============================================================================

locals {
  # The annotated file keeps its "_" documentation keys; AWS rejects unknown
  # top-level policy elements, so they are stripped before upload.
  boundary_document = jsondecode(file("${path.module}/../../../policies/iam/permission-boundaries.json"))
  boundary_policy   = jsonencode({ for key, value in local.boundary_document : key => value if !startswith(key, "_") })
}

# -----------------------------------------------------------------------------
# Permission boundary
# -----------------------------------------------------------------------------

resource "aws_iam_policy" "workload_permission_boundary" {
  name        = "${upper(var.name_prefix)}-WorkloadPermissionBoundary"
  description = "Maximum permissions for roles in the workload account. IAM writes, Organizations and security-tooling changes are denied."
  policy      = local.boundary_policy
}

# -----------------------------------------------------------------------------
# Security account -> workload account, read only
# -----------------------------------------------------------------------------

resource "aws_iam_role" "security_read" {
  name                 = "${upper(var.name_prefix)}-SecurityAccountReadRole"
  description          = "Read-only access for the Security account. Requires MFA and organization membership."
  max_session_duration = 3600

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${var.security_account_id}:root" }
        Action    = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:PrincipalOrgID" = var.organization_id
          }
          Bool = {
            "aws:MultiFactorAuthPresent" = "true"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "security_read" {
  name = "SecurityReadAccess"
  role = aws_iam_role.security_read.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "guardduty:Get*",
          "guardduty:List*",
          "cloudtrail:Get*",
          "cloudtrail:List*",
          "cloudtrail:LookupEvents",
        ]
        Resource = "*"
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# Boundary proof role (intentionally over-privileged)
# -----------------------------------------------------------------------------

resource "aws_iam_role" "demo_workload" {
  name                 = "${upper(var.name_prefix)}-DemoWorkloadRole"
  description          = "Holds AdministratorAccess but is capped by the permission boundary. Used to prove the boundary works."
  max_session_duration = 3600
  permissions_boundary = aws_iam_policy.workload_permission_boundary.arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${var.workload_account_id}:root" }
        Action    = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:PrincipalOrgID" = var.organization_id
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "demo_admin" {
  role       = aws_iam_role.demo_workload.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
      }
    ]
  })
}
