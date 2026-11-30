variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "organization_id" {
  description = "AWS Organization ID (o-xxxxxxxxxx) used in trust-policy conditions"
  type        = string
}

variable "security_account_id" {
  description = "Account ID of the Security account (allowed to assume the read role, with MFA)"
  type        = string
}

variable "workload_account_id" {
  description = "Account ID of the Workload account (this module deploys into it)"
  type        = string
}
