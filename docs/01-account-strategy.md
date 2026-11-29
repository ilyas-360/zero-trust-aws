# Account Strategy — Target Architecture

## Target account separation (design, not deployed)

| Account | Responsibility | Guardrails |
|---|---|---|
| Management | AWS Organizations, billing, organization administration | No workloads; tightly restricted administrators |
| Security | Delegated GuardDuty/Security Hub, security automation | Separate admin access, findings aggregation |
| Logging | Centralized organization audit logs | Restricted write-only ingestion; retention and access controls |
| Network | Shared network services, TGW, controlled egress | Explicit routing; no unrestricted transitive access |
| Workload | Application infrastructure | Private subnets; least privilege; boundary policies |

The Terraform baseline currently runs in one account and does not create these accounts. Multi-account implementation is future work.

## Organization guardrails

SCP examples should be reviewed by a qualified AWS administrator before attachment. SCPs do not grant permissions, and the management account is not restricted by SCPs. Avoid policies that could lock administrators out of recovery operations. Test in a disposable organization first.
