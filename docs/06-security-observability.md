# Security Observability

## Implemented in Terraform

- CloudTrail regional trail with management events, multi-region capture, and log-file validation
- S3 log destination with public access block, versioning, server-side encryption, lifecycle expiration
- VPC Flow Logs to CloudWatch Logs

## Optional

GuardDuty detector and Security Hub with AWS Foundational Security Best Practices can be enabled via variables. These services may incur charges; disabled by default.

## Target multi-account design

Security account as delegated administrator, automatic member enrollment, Security Hub aggregation, EventBridge alert routing, and Logging account organization trail. These features are not deployed by the current baseline.
