# Zero Trust AWS Security Architecture

![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC) ![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900) ![Security](https://img.shields.io/badge/Focus-Cloud%20Security-blue)

A portfolio project demonstrating how to apply Zero Trust principles to AWS infrastructure using Infrastructure as Code.

> **Scope and honesty:** The Terraform currently deploys a security-focused **single-account demonstration baseline**. The multi-account landing-zone architecture in the design documents is the target architecture and is not claimed to be fully deployed. Optional paid services are disabled by default.

## What is implemented in Terraform

- VPC with DNS support and two isolated private subnets across Availability Zones
- No Internet Gateway, NAT Gateway, or public IP assignment
- VPC Flow Logs to CloudWatch Logs with configurable retention
- S3 bucket for CloudTrail logs: public access blocked, encryption, versioning, lifecycle retention, and CloudTrail delivery permissions
- Regional account CloudTrail with management events and log-file validation
- Optional GuardDuty detector and Security Hub with AWS Foundational Security Best Practices
- Terraform outputs and CI validation

## Target architecture

The target design separates Management, Security, Logging, Network, and Workload accounts; applies organization guardrails (SCPs); centralizes detection and audit logs; and uses Transit Gateway segmentation for controlled hybrid connectivity. See [Architecture](ARCHITECTURE.md) and [Account Strategy](docs/01-account-strategy.md).

## Repository map

```
terraform/             Deployable baseline (single account)
policies/              Reviewed policy examples
docs/                  Design, deployment, and validation guides
scripts/               Local validation helpers
verification/           Evidence checklist and status template
diagrams/               Architecture diagram sources/images (to be added)
.github/workflows/      CI checks
```

## Quick start (validation only)

Requirements: Terraform >= 1.5, AWS provider 5.x, AWS CLI, and optionally Python 3.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform fmt -recursive
terraform init
terraform validate
terraform plan
```

The plan is not a deployment. Review it before applying. For deployment instructions and cost notes, see [Deployment](docs/08-deployment-guide.md).

## Security and cost defaults

- GuardDuty and Security Hub are **off by default**; enabling them may incur charges.
- This baseline does not create compute, NAT, public subnets, or internet routing.
- VPC Flow Logs and CloudTrail/S3 storage can incur charges.
- No credentials, account IDs, Terraform state, or real findings should be committed.
- A demo in one account is not equivalent to a fully deployed multi-account landing zone.

## Evidence

Use the checklist in [verification/README.md](verification/README.md). Only attach screenshots and test results that you personally captured from your AWS account. Clearly label design-only or not-deployed items.

## Security validation

```bash
python3 scripts/validate_json.py
python3 scripts/check_repo.py
```

## Project status

| Layer | Status |
|---|---|
| Design: multi-account Zero Trust landing zone | Documented target architecture |
| Terraform: single-account private network baseline | Implemented; validate locally |
| Central CloudTrail S3 destination | Implemented in code; not deployed unless you deploy |
| GuardDuty / Security Hub | Optional; disabled by default |
| Multi-account SCP application | Policy examples; not applied by baseline |
| Transit Gateway / Site-to-Site VPN / centralized NAT | Target design; not deployed in baseline |
| Evidence screenshots | User-captured; see checklist |
| CI | Terraform format/validate and policy JSON checks configured |

## Skills demonstrated

Cloud security architecture, Terraform, AWS networking, audit logging, threat detection, IAM/SCP design concepts, security validation, documentation, GitHub Actions.

**Author:** Ilyas Benkhadra — Cybersecurity Engineering, ENSA Oujda.
