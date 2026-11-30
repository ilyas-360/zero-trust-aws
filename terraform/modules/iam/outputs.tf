output "boundary_policy_arn" {
  description = "ARN of the workload permission boundary"
  value       = aws_iam_policy.workload_permission_boundary.arn
}

output "security_read_role_arn" {
  description = "ARN of the read-only role the Security account can assume"
  value       = aws_iam_role.security_read.arn
}

output "demo_role_arn" {
  description = "ARN of the boundary demo role"
  value       = aws_iam_role.demo_workload.arn
}
