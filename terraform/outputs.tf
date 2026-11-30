# =============================================================================
# Outputs - values you need for the verification steps
# =============================================================================

output "organization_id" {
  description = "AWS Organization ID (o-xxxxxxxxxx)"
  value       = module.organizations.organization_id
}

output "organizational_unit_ids" {
  description = "OU name => OU ID"
  value       = module.organizations.ou_ids
}

output "scp_ids" {
  description = "SCP name => policy ID"
  value       = module.organizations.scp_ids
}

output "cloudtrail_arn" {
  description = "ARN of the organization trail (lives in the Management account)"
  value       = module.logging.trail_arn
}

output "log_bucket_name" {
  description = "S3 bucket in the Logging account that receives all CloudTrail logs"
  value       = module.logging.bucket_name
}

output "log_kms_key_arn" {
  description = "KMS key (Logging account) that encrypts the log bucket and trail"
  value       = module.logging.kms_key_arn
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID in the Security account"
  value       = module.security.guardduty_detector_id
}

output "alerts_topic_arn" {
  description = "SNS topic that receives high-severity GuardDuty findings"
  value       = module.security.alerts_topic_arn
}

output "demo_role_arn" {
  description = "Over-privileged demo role capped by the permission boundary"
  value       = module.iam.demo_role_arn
}

output "security_read_role_arn" {
  description = "Role in the Workload account that the Security account can assume (MFA + org-scoped)"
  value       = module.iam.security_read_role_arn
}

output "transit_gateway_id" {
  description = "Transit Gateway ID (null while deploy_network = false)"
  value       = try(module.networking[0].transit_gateway_id, null)
}

output "workload_vpc_id" {
  description = "Workload VPC ID (null while deploy_network = false)"
  value       = try(module.networking[0].workload_vpc_id, null)
}
