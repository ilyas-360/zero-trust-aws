output "organization_id" {
  description = "Organization ID (o-xxxxxxxxxx)"
  value       = aws_organizations_organization.this.id
}

output "root_id" {
  description = "Organization root ID (r-xxxx)"
  value       = local.root_id
}

output "ou_ids" {
  description = "OU name => OU ID"
  value       = { for name, ou in aws_organizations_organizational_unit.this : name => ou.id }
}

output "scp_ids" {
  description = "SCP name => policy ID"
  value       = { for name, policy in aws_organizations_policy.scp : name => policy.id }
}
