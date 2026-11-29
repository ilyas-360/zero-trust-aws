# Scale Trade-offs

The baseline intentionally keeps deployment small and cost-aware. A production landing zone should consider:

- AWS Control Tower / account vending for consistent account provisioning
- IAM Identity Center permission sets for workforce access
- AWS IPAM for CIDR allocation
- Transit Gateway with explicit route-table segmentation
- Centralized egress inspection and AWS Network Firewall where appropriate
- GuardDuty and Security Hub delegated administration
- AWS Config and compliance aggregation
- S3 Object Lock for retention requirements (with deliberate governance/compliance decisions)
- Remote Terraform state in a dedicated encrypted bucket with locking and restricted access

These are design extensions, not current deployment claims.
