# Architecture and Design Decisions

## Implemented demo slice vs. target architecture

This repository separates the **implemented Terraform baseline** from the **target multi-account architecture**. Terraform in `terraform/` deploys a single-account private network, flow logs, and a regional CloudTrail trail with an encrypted S3 destination. GuardDuty and Security Hub are optional toggles. It does not create five accounts, Transit Gateway, centralized NAT, VPN, delegated administration, or SCP attachments.

## Target multi-account layout

```mermaid
flowchart TB
  Root[AWS Organizations Root]
  Root --> M[Management account]
  Root --> S[Security OU / Security account]
  Root --> I[Infrastructure OU]
  I --> L[Logging account]
  I --> N[Network account]
  Root --> W[Workload OU / Workload account]
  W --> V[Private workload VPC]
  V --> T[Transit Gateway - target design]
  N --> T
  T --> E[Controlled egress - target design]
  S --> D[GuardDuty and Security Hub aggregation - target design]
  L --> C[Organization CloudTrail and central log storage - target design]
```

## Implemented baseline

- One VPC, two private subnets, route tables with local routes only.
- No public IP assignment, Internet Gateway, NAT Gateway or default internet route.
- VPC Flow Logs shipped to CloudWatch Logs.
- CloudTrail regional trail with management events, log-file validation and S3 destination.
- S3 destination with public-access blocking, versioning, encryption and retention lifecycle.
- GuardDuty/Security Hub toggles disabled by default to prevent unexpected cost.

## Zero Trust mapping

| Principle | Baseline evidence | Target extension |
|---|---|---|
| Explicit verification | IAM access uses AWS identity/temporary credentials; no app access created | IAM Identity Center + MFA + scoped permission sets |
| Least privilege | No workload role or broad IAM grants created by demo | Permission boundaries and scoped cross-account roles |
| Assume breach | Private-only subnets and flow logging | Account isolation, TGW route-table segmentation |
| Continuous monitoring | CloudTrail + Flow Logs | Delegated GuardDuty, Security Hub, Config, alert routing |
| Reduce blast radius | Single-account baseline deliberately limited | Separate Security, Logging, Network, Workload accounts |

## Threats and limitations

- Private subnets with no egress do not make workloads magically safe; they also prevent package downloads and management access unless controlled endpoints or egress are added.
- A single-account demonstration cannot prove organization-level isolation.
- CloudTrail and Flow Logs provide visibility, not automatic incident response.
- S3 versioning is not WORM/Object Lock. The bucket policy and account permissions must be reviewed; true retention lock requires deliberate Object Lock configuration.
- GuardDuty/Security Hub costs depend on usage and region.

## Architecture diagram

Create a polished diagram using the target architecture and clearly distinguish **implemented demo** from **planned target**. See the screenshot/evidence checklist for naming conventions.
