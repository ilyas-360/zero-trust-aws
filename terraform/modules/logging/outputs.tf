output "trail_arn" {
  description = "ARN of the organization trail"
  value       = aws_cloudtrail.org.arn
}

output "bucket_name" {
  description = "Name of the log bucket"
  value       = aws_s3_bucket.logs.id
}

output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = aws_kms_key.cloudtrail.arn
}
