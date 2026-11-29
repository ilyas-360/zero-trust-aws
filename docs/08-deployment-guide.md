# Deployment Guide

## 0. Cost and safety

This project creates AWS resources. CloudTrail, S3 storage, CloudWatch Logs/Flow Logs, GuardDuty, and Security Hub can incur charges. Optional GuardDuty and Security Hub are off by default. No NAT Gateway, EC2, internet gateway, or public IP is created by this baseline.

Use a dedicated sandbox account if possible. Do not use root credentials. Confirm that the IAM identity has permissions for the resources Terraform manages. Do not paste credentials into files or commit state.

## 1. Prerequisites

- Terraform 1.5+
- AWS CLI v2
- AWS account and IAM role/user authorized to deploy the baseline
- AWS region selected; default is eu-west-1

Authenticate using a profile or SSO session, for example:

```bash
aws configure sso
aws sso login --profile sandbox
export AWS_PROFILE=sandbox
aws sts get-caller-identity
```

Verify that the returned account is the sandbox account you intend to use.

## 2. Validate before deploying

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform fmt -recursive
terraform init
terraform validate
terraform plan
```

Read the plan. Confirm region/account, resource names, and cost. If plan shows resources you do not understand, stop and review.

## 3. Deploy

Only after reviewing the plan:

```bash
terraform apply
```

Type `yes` only after reviewing the proposed changes.

## 4. Verify

```bash
terraform output
aws ec2 describe-vpcs --filters Name=tag:Name,Values=zt-portfolio-vpc
aws ec2 describe-flow-logs --filter Name=resource-id,Values=$(terraform output -raw vpc_id)
aws cloudtrail describe-trails --include-shadow-trails
aws s3api get-public-access-block --bucket $(terraform output -raw cloudtrail_bucket)
```

In AWS console capture the evidence listed in `verification/README.md`.

## 5. Optional detections

GuardDuty and Security Hub are disabled by default. Before enabling, review the latest regional pricing and permissions. Set the toggles in `terraform.tfvars`, run plan, inspect the changes, then apply. Do not enable services simply to create a screenshot.

## 6. Destroy demo resources

After capturing evidence and when you no longer need the deployment:

```bash
terraform plan -destroy
terraform destroy
```

Review the plan. The CloudTrail S3 bucket uses `force_destroy=false`; empty its objects and versions manually if Terraform cannot delete it. Never delete logs you need to retain.
