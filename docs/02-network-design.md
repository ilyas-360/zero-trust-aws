# Network Design

## Implemented baseline

- One VPC (default CIDR 10.20.0.0/16)
- Two private subnets in separate available AZs
- No public IP auto-assignment
- No Internet Gateway, NAT Gateway, or internet default route
- VPC Flow Logs to CloudWatch Logs

This deliberately provides no outbound internet access. For production workloads, add controlled egress or VPC endpoints with threat controls and monitoring.

## Target extension

Transit Gateway hub-and-spoke with dedicated Network account, explicit TGW route tables, workload isolation, and centralized egress. Do not claim TGW, VPN, NAT or multi-account isolation are deployed based on this repository's current baseline.
