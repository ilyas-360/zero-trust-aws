variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "aws_region" {
  description = "Home region of the organization trail and the KMS key"
  type        = string
}

variable "organization_id" {
  description = "AWS Organization ID (o-xxxxxxxxxx), used in the bucket policy path"
  type        = string
}

variable "management_account_id" {
  description = "Management account ID (the organization trail is created there)"
  type        = string
}

variable "logging_account_id" {
  description = "Logging account ID (owns the bucket and the KMS key)"
  type        = string
}

variable "log_retention_days" {
  description = "Days before log objects expire"
  type        = number
}

variable "allow_log_deletion" {
  description = "Teardown switch: true removes the delete-deny statement and enables force_destroy"
  type        = bool
}
