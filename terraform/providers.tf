# =============================================================================
# Providers - one alias per AWS account
# =============================================================================
# Terraform runs with MANAGEMENT account credentials (your CLI profile).
# Every other account is reached by assuming the OrganizationAccountAccessRole
# that AWS Organizations creates automatically in each member account.
#
# allowed_account_ids is a safety net: if a provider ever resolves to the wrong
# account, Terraform stops instead of deploying into it.
# =============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.12"
    }
  }
}

locals {
  default_tags = {
    Project   = "zero-trust-aws"
    ManagedBy = "terraform"
  }
}

provider "aws" {
  alias               = "management"
  region              = var.aws_region
  allowed_account_ids = [var.management_account_id]

  default_tags {
    tags = local.default_tags
  }
}

provider "aws" {
  alias               = "security"
  region              = var.aws_region
  allowed_account_ids = [var.security_account_id]

  assume_role {
    role_arn     = "arn:aws:iam::${var.security_account_id}:role/${var.org_access_role_name}"
    session_name = "terraform-security"
  }

  default_tags {
    tags = local.default_tags
  }
}

provider "aws" {
  alias               = "logging"
  region              = var.aws_region
  allowed_account_ids = [var.logging_account_id]

  assume_role {
    role_arn     = "arn:aws:iam::${var.logging_account_id}:role/${var.org_access_role_name}"
    session_name = "terraform-logging"
  }

  default_tags {
    tags = local.default_tags
  }
}

provider "aws" {
  alias               = "network"
  region              = var.aws_region
  allowed_account_ids = [var.network_account_id]

  assume_role {
    role_arn     = "arn:aws:iam::${var.network_account_id}:role/${var.org_access_role_name}"
    session_name = "terraform-network"
  }

  default_tags {
    tags = local.default_tags
  }
}

provider "aws" {
  alias               = "workload"
  region              = var.aws_region
  allowed_account_ids = [var.workload_account_id]

  assume_role {
    role_arn     = "arn:aws:iam::${var.workload_account_id}:role/${var.org_access_role_name}"
    session_name = "terraform-workload"
  }

  default_tags {
    tags = local.default_tags
  }
}
