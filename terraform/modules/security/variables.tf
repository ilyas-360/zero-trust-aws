variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "security_account_id" {
  description = "Account ID of the Security account (delegated administrator)"
  type        = string
}

variable "alert_email" {
  description = "E-mail address for high-severity GuardDuty alerts (empty = no subscription)"
  type        = string
}
