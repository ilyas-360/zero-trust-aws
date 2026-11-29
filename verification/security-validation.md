# Security Validation Results

Use this table as a record. These entries are intentionally **Not run** until you perform each test.

| Test | Expected | Actual | Date | Evidence |
|---|---|---|---|---|
| Terraform fmt | No formatting changes | Not run | — | — |
| Terraform init | Providers downloaded; init successful | Not run | — | — |
| Terraform validate | Configuration valid | Not run | — | — |
| VPC subnet settings | Private subnets, no auto public IP | Not run | — | — |
| Route table inspection | No internet default route | Not run | — | — |
| Flow Logs inspection | Flow log configured and destination present | Not run | — | — |
| CloudTrail inspection | Logging enabled, multi-region, management events | Not run | — | — |
| S3 protection inspection | Public access blocked, versioning, encryption | Not run | — | — |
