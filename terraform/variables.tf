# =============================================================================
# Input variables
# =============================================================================
# Real values go in terraform.tfvars (git-ignored). See terraform.tfvars.example.
# =============================================================================

variable "aws_region" {
  description = "Primary AWS region (home region of the organization trail, GuardDuty, Security Hub and the VPCs)"
  type        = string
  default     = "eu-west-1"
}

variable "name_prefix" {
  description = "Short lowercase prefix used in resource names (S3 bucket, trail, KMS alias, SNS topic)"
  type        = string
  default     = "zt"

  validation {
    condition     = can(regex("^[a-z0-9-]{2,12}$", var.name_prefix))
    error_message = "name_prefix must be 2-12 characters: lowercase letters, digits and hyphens."
  }
}

variable "allowed_regions" {
  description = "Regions permitted by the region-restriction SCP. Every other region is denied for regional services."
  type        = list(string)
  default     = ["eu-west-1", "eu-west-3"]
}

variable "org_access_role_name" {
  description = "Role that AWS Organizations creates in member accounts and that Terraform assumes"
  type        = string
  default     = "OrganizationAccountAccessRole"
}

# -----------------------------------------------------------------------------
# Account IDs - 12 digits each, created beforehand (see docs/08-deployment-guide.md)
# -----------------------------------------------------------------------------

variable "management_account_id" {
  description = "AWS account ID of the Management account (the one Terraform runs from)"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.management_account_id))
    error_message = "management_account_id must be exactly 12 digits."
  }
}

variable "security_account_id" {
  description = "AWS account ID of the Security account (GuardDuty and Security Hub delegated administrator)"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.security_account_id))
    error_message = "security_account_id must be exactly 12 digits."
  }
}

variable "logging_account_id" {
  description = "AWS account ID of the Logging account (organization CloudTrail bucket + KMS key)"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.logging_account_id))
    error_message = "logging_account_id must be exactly 12 digits."
  }
}

variable "network_account_id" {
  description = "AWS account ID of the Network account (Transit Gateway + egress VPC)"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.network_account_id))
    error_message = "network_account_id must be exactly 12 digits."
  }
}

variable "workload_account_id" {
  description = "AWS account ID of the Workload account (private VPC, permission-boundary demo role)"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.workload_account_id))
    error_message = "workload_account_id must be exactly 12 digits."
  }
}

# -----------------------------------------------------------------------------
# Networking (stage 3 - only deployed when deploy_network = true)
# -----------------------------------------------------------------------------

variable "deploy_network" {
  description = "Deploy the Transit Gateway, centralized egress and workload VPC. Bills hourly (NAT gateway + TGW attachments): enable only while validating."
  type        = bool
  default     = false
}

variable "vpc_cidr_workload" {
  description = "CIDR block of the workload VPC (private subnets only)"
  type        = string
  default     = "10.2.0.0/16"
}

variable "vpc_cidr_egress" {
  description = "CIDR block of the centralized egress VPC in the Network account"
  type        = string
  default     = "10.3.0.0/16"
}

# -----------------------------------------------------------------------------
# Logging and alerting
# -----------------------------------------------------------------------------

variable "log_retention_days" {
  description = "Days before CloudTrail log objects expire from the S3 bucket"
  type        = number
  default     = 365
}

variable "allow_log_deletion" {
  description = "TEARDOWN SWITCH. false = bucket policy denies all object deletion (immutable logs). Set true only to destroy the lab."
  type        = bool
  default     = false
}

variable "alert_email" {
  description = "E-mail address that receives high-severity GuardDuty alerts. Leave empty to skip the subscription."
  type        = string
  default     = ""

  validation {
    condition     = var.alert_email == "" || can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be empty or a valid e-mail address."
  }
}
