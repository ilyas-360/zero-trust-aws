output "transit_gateway_id" {
  description = "Transit Gateway ID (Network account)"
  value       = aws_ec2_transit_gateway.this.id
}

output "workload_vpc_id" {
  description = "Workload VPC ID (Workload account)"
  value       = aws_vpc.workload.id
}

output "egress_vpc_id" {
  description = "Egress VPC ID (Network account)"
  value       = aws_vpc.egress.id
}

output "nat_gateway_id" {
  description = "Centralized NAT gateway ID"
  value       = aws_nat_gateway.egress.id
}
