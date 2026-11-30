# Zero Trust Multi-Account AWS Security Architecture

> **Enterprise-style Zero Trust environment** simulating a real enterprise security posture across a multi-account AWS landing zone — with a designed hybrid on-premises link, centralized observability, and defense-in-depth at every layer.

![Status](https://img.shields.io/badge/Status-Actively%20Building-blue)
[![Terraform CI](https://github.com/ilyas-360/zero-trust-aws/actions/workflows/terraform-plan.yml/badge.svg)](https://github.com/ilyas-360/zero-trust-aws/actions/workflows/terraform-plan.yml)
![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC)
![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900)
![Zero Trust](https://img.shields.io/badge/Security-Zero%20Trust-red)
![SAA](https://img.shields.io/badge/AWS-Solutions%20Architect%20Associate-FF9900)

**AWS Certified Solutions Architect – Associate (SAA-C03) | CCNA | Final-year Cybersecurity Engineering Student, ENSA Oujda**

---

## What This Is

Most AWS environments are flat and over-permissioned — one compromised credential can cascade across the entire organization.

This project builds the opposite: a multi-account AWS environment where **every trust assumption is explicit, every permission is scoped to minimum viability, and every account is a hard boundary** — not a naming convention.

It directly answers the question recruiters and interviewers ask:

> *"Can you actually build secure cloud infrastructure — or just describe it?"*

This builds directly on my previous [CCNA Enterprise Hybrid Networking Lab](https://github.com/ilyas-360/AWS-Cloud-Security-Foundations).

---

## Architecture Overview

```mermaid
flowchart TD
    Org["AWS Organizations<br/>Root + SCPs"] --> Mgmt["Management Account<br/>Billing · SCPs · Org CloudTrail · no workloads"]
    Org --> Sec["Security Account<br/>GuardDuty Admin · Security Hub Aggregator"]
    Org --> Log["Logging Account<br/>Immutable CloudTrail · Flow Logs planned"]
    Org --> Net["Network Account<br/>Transit Gateway · Centralized Egress"]
    Org --> Work["Workload Account<br/>Private VPC · Permission Boundary"]

    Net <-.->|"Site-to-Site VPN · design only"| OnPrem["On-Prem Simulation<br/>EC2 Customer Gateway"]
    Sec -->|"Aggregates findings"| Hub["Security Hub Dashboard"]
    Log -->|"Organization Trail"| S3["Immutable S3<br/>deny-delete bucket policy"]
```

| Account | Purpose | Key Controls |
|---|---|---|
| **Management** | Billing, Organizations, SCP enforcement, organization trail | Root MFA enabled (manual step), no workloads run here |
| **Security** | GuardDuty delegated admin, Security Hub aggregator | Detection operated from an account workloads cannot reach |
| **Logging** | CloudTrail evidence store (VPC Flow Logs planned) | Deny-delete bucket policy + versioning + KMS encryption — attackers cannot erase logs |
| **Network** | Transit Gateway, centralized egress | No internet gateway in workload accounts |
| **Workload** | Application resources | Permission boundary on workload roles, private subnets only |

> Full account strategy and OU design: [docs/01-account-strategy.md](docs/01-account-strategy.md)

---

## Zero Trust Pillars

| Pillar | Implementation |
|---|---|
| **Never trust, always verify** | MFA + `aws:PrincipalOrgID` enforced on the cross-account security role; account IDs pinned in every Terraform provider |
| **Least privilege everywhere** | Permission boundary caps maximum permissions on workload roles, even one holding `AdministratorAccess` |
| **Assume breach** | Blast radius contained per account — compromised workload cannot touch logging or security tooling |
| **Just-in-time access** | Role sessions capped at 1 hour — this project creates no IAM users and no long-lived access keys |
| **Continuous verification** | GuardDuty + CloudTrail + Security Hub aggregating findings across accounts, with e-mail alerts on high severity |

> Deep dive: [docs/04-zero-trust-pillars.md](docs/04-zero-trust-pillars.md)

---

## Key Security Controls

### Service Control Policies (SCPs)
Hard guardrails at the OU level — cannot be overridden from inside a member account, even by its root user:

| Policy | Threat Closed |
|---|---|
| `deny-root-usage.json` | Blocks all API calls from root credentials in member accounts |
| `deny-disable-cloudtrail.json` | Member accounts cannot stop, delete or modify CloudTrail — attackers cannot erase their tracks |
| `deny-region-restriction.json` | Restricts regional activity to approved regions |
| `enforce-imdsv2.json` | Forces IMDSv2 on EC2 — reduces SSRF-to-credential-theft risk |

> Annotated policy files: [policies/scps/](policies/scps/)

### IAM Architecture
- **Permission boundary** caps maximum permissions on workload roles — closes IAM privilege escalation paths
- **Boundary proof role** holds `AdministratorAccess` on purpose, so the cap is demonstrated, not just claimed
- **Cross-account trust** scoped with `aws:PrincipalOrgID` — external accounts categorically excluded

> Role assumption chain walkthrough: [docs/03-iam-design.md](docs/03-iam-design.md)

### Network Micro-Segmentation
- Workload VPC has **no public subnets and no internet gateway** — all egress routes through centralized NAT in the Network account
- Default security group locked down (no rules); NACL backstop planned
- Transit Gateway with a dedicated route table for workloads — a default route to egress and nothing else, so workload accounts cannot reach each other directly

### Hybrid Connectivity *(design only — not yet implemented in Terraform)*
On-premises simulated via EC2 customer gateway connected through **Site-to-Site VPN** to Transit Gateway in the Network account — replicating the real enterprise pattern of controlled, audited hybrid access.

> VPN configuration and routing: [docs/05-hybrid-connectivity.md](docs/05-hybrid-connectivity.md)

### Observability & Detection

```
All Accounts
    │
    ├── CloudTrail (Organization Trail) ──────► KMS-encrypted S3 (Logging Account, deny-delete)
    │
    ├── GuardDuty (delegated admin) ──────────► Security Account (aggregated findings)
    │                                                │
    ├── VPC Flow Logs (planned) ─────────────────────┤
    │                                                ▼
    └── AWS Config (planned) ────────────────────► Security Hub Dashboard
```

Key design principle: **detection that can be disabled by an attacker is not detection.** GuardDuty findings aggregate to the Security account — a compromised workload account cannot suppress them.

> Detection scenarios and findings: [docs/06-security-observability.md](docs/06-security-observability.md)

---

## Implementation Status *(November 2026 — Actively Building)*

| Component | Status | Notes |
|---|---|---|
| Account structure + OU design | ✅ Complete | Diagrams and docs finalized |
| SCP policies (4 core guardrails) | ✅ Written | Attached to every OU by `modules/organizations` |
| IAM permission boundary + proof role | ✅ Written | `modules/iam` |
| CloudTrail organization trail + log bucket | ✅ Written | `modules/logging`, KMS-encrypted, deny-delete bucket policy |
| GuardDuty + Security Hub | ✅ Written | `modules/security`, delegated admin + e-mail alerting |
| VPC + Transit Gateway + centralized egress | ✅ Written | `modules/networking`, opt-in because it bills hourly |
| GitHub Actions CI | ✅ Running | Format, validate, policy JSON, Checkov |
| Deployment + verification screenshots | 🔄 In Progress | Added as each stage is deployed — see [verification/](verification/) |
| Site-to-Site VPN | 📋 Design only | Configuration documented, no Terraform yet |
| VPC Flow Logs, AWS Config, Security Hub standards | 📋 Planned | Standards need Config recorders in every account |
| 10x scale extensions | 📋 Planned | Control Tower, IPAM, Network Firewall |

A component counts as deployed only after its screenshot exists in `verification/`. Updates are pushed as Terraform stages are deployed and evidence is added.

---

## Quick Start

```bash
git clone https://github.com/ilyas-360/zero-trust-aws.git
cd zero-trust-aws

# Start with the architecture
cat docs/01-account-strategy.md

# Review security controls
ls policies/scps/

# Explore Terraform modules
cd terraform/modules/
```

> **Deploying it:** step-by-step guide in [docs/08-deployment-guide.md](docs/08-deployment-guide.md); every control has a matching test in [docs/09-security-validation.md](docs/09-security-validation.md).
> **Cost note:** Resources are spun up for validation and destroyed immediately. The value is in reproducible IaC.

---

## What I Would Change at 10x Scale

> Full analysis: [docs/07-scale-tradeoffs.md](docs/07-scale-tradeoffs.md)

At 50+ accounts, several manual processes become bottlenecks:

- **AWS Control Tower** — automated account vending, new accounts from template in minutes
- **IAM Identity Center** — single SSO entry point with permission sets replacing manual role chains
- **Centralized IPAM** — automated CIDR allocation across hundreds of VPCs with no overlap
- **AWS Network Firewall** — deep packet inspection at egress VPC, replacing Security Group-only controls
- **Delegated administration** — every security service operated independently from the Security account

---

## Repository Structure

```
zero-trust-aws/
├── diagrams/               # Architecture diagram source (Mermaid)
├── terraform/
│   └── modules/            # organizations · iam · networking · security · logging
├── policies/
│   ├── scps/               # Annotated SCP JSON files
│   └── iam/                # Permission boundary + role assumption chains
├── docs/                   # Numbered design decisions (01 → 07), deployment (08), validation (09)
├── verification/           # Screenshots and test results
└── .github/workflows/      # CI — format, validate, policy JSON, Checkov
```

---

## Author

**Ilyas Benkhadra**
Final-year Cybersecurity Engineering student, ENSA Oujda
Specialization: Cloud Security Engineering

**AWS Certified Solutions Architect – Associate (SAA-C03)** | March 2026
**CCNA** | Enterprise hybrid networking foundation
📍 Morocco — Open to final-year (PFE) internships starting early 2027 in Cloud Security, DevSecOps, Infrastructure Security

Previous project: [AWS-Cloud-Security-Foundations](https://github.com/ilyas-360/AWS-Cloud-Security-Foundations) — CCNA Enterprise Hybrid Lab

[![GitHub](https://img.shields.io/badge/GitHub-ilyas--360-181717)](https://github.com/ilyas-360)
