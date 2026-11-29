# Security Validation Plan

Tests below are **planned checks** until results and evidence are added. Do not mark them passed without performing them.

| ID | Test | Expected result | Status |
|---|---|---|---|
| NET-01 | Inspect VPC subnets | Both subnets private; no public IP auto-assignment | Not run |
| NET-02 | Inspect VPC route tables | No 0.0.0.0/0 internet route; no IGW/NAT | Not run |
| LOG-01 | Inspect VPC Flow Logs | Flow log exists and destination log group configured | Not run |
| CT-01 | Inspect CloudTrail trail | Multi-region, management events, logging enabled | Not run |
| S3-01 | Inspect log bucket public access | All four public-access-block settings enabled | Not run |
| S3-02 | Inspect bucket encryption | SSE-S3 default encryption enabled | Not run |
| GD-01 | Enable GuardDuty toggle and verify detector | Detector enabled (optional; cost applies) | Not run |
| SH-01 | Enable Security Hub and verify standard | AWS FSBP standard subscribed (optional; cost applies) | Not run |

## Evidence capture

For each test, record date/time, account alias or redacted account identifier, region, result, and screenshot filename. Avoid screenshots containing access keys, secret values, personal data, or sensitive account details.
