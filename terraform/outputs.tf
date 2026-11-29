output "account_id" {
  description = "AWS account used by this deployment."
  value       = data.aws_caller_identity.current.account_id
}

output "region" {
  value = var.aws_region
}

output "vpc_id" {
  value = aws_vpc.demo.id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "flow_logs_group" {
  value = aws_cloudwatch_log_group.vpc_flow.name
}

output "cloudtrail_name" {
  value = aws_cloudtrail.trail.name
}

output "cloudtrail_bucket" {
  value = aws_s3_bucket.trail.bucket
}

output "guardduty_enabled" {
  value = var.enable_guardduty
}

output "securityhub_enabled" {
  value = var.enable_securityhub
}
