variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "workload_account_id" {
  description = "Account ID the Transit Gateway is shared with (via AWS RAM)"
  type        = string
}

variable "workload_vpc_cidr" {
  description = "CIDR of the workload VPC (two private /24 subnets are carved from it)"
  type        = string
}

variable "egress_vpc_cidr" {
  description = "CIDR of the centralized egress VPC"
  type        = string
}
