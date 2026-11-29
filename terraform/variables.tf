variable "aws_region" {
  description = "AWS deployment region."
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Short project prefix used in resource names."
  type        = string
  default     = "zt-portfolio"
  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "project_name must be 3-20 lowercase letters, digits, or hyphens."
  }
}

variable "vpc_cidr" {
  description = "CIDR for the demo VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "subnet_cidrs" {
  description = "Two private subnet CIDRs."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
  validation {
    condition     = length(var.subnet_cidrs) == 2
    error_message = "Provide exactly two subnet CIDRs."
  }
}

variable "flow_log_retention_days" {
  description = "CloudWatch retention for VPC flow logs."
  type        = number
  default     = 30
}

variable "cloudtrail_retention_days" {
  description = "S3 lifecycle retention for CloudTrail objects. Set 0 to disable expiration."
  type        = number
  default     = 365
}

variable "enable_guardduty" {
  description = "Enable GuardDuty. May incur usage charges. Default false."
  type        = bool
  default     = false
}

variable "enable_securityhub" {
  description = "Enable Security Hub. May incur usage charges. Default false."
  type        = bool
  default     = false
}
