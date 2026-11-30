# =============================================================================
# Zero Trust Multi-Account AWS - root module
# =============================================================================
# Deployment order is encoded in depends_on:
#   organizations -> logging / security / iam -> (optional) networking
#
# Which account each module touches:
#   organizations : management
#   logging       : logging (bucket + KMS) and management (organization trail)
#   security      : management (delegation) and security (detectors, alerts)
#   iam           : workload
#   networking    : network (TGW, egress VPC) and workload (VPC, attachment)
# =============================================================================

module "organizations" {
  source = "./modules/organizations"

  providers = {
    aws = aws.management
  }

  allowed_regions = var.allowed_regions
}

module "logging" {
  source = "./modules/logging"

  providers = {
    aws.management = aws.management
    aws.logging    = aws.logging
  }

  name_prefix           = var.name_prefix
  aws_region            = var.aws_region
  organization_id       = module.organizations.organization_id
  management_account_id = var.management_account_id
  logging_account_id    = var.logging_account_id
  log_retention_days    = var.log_retention_days
  allow_log_deletion    = var.allow_log_deletion

  depends_on = [module.organizations]
}

module "security" {
  source = "./modules/security"

  providers = {
    aws.management = aws.management
    aws.security   = aws.security
  }

  name_prefix         = var.name_prefix
  security_account_id = var.security_account_id
  alert_email         = var.alert_email

  depends_on = [module.organizations]
}

module "iam" {
  source = "./modules/iam"

  providers = {
    aws = aws.workload
  }

  name_prefix         = var.name_prefix
  organization_id     = module.organizations.organization_id
  security_account_id = var.security_account_id
  workload_account_id = var.workload_account_id

  depends_on = [module.organizations]
}

# -----------------------------------------------------------------------------
# Stage 3 - networking (opt-in, bills hourly)
# -----------------------------------------------------------------------------

resource "aws_ram_sharing_with_organization" "this" {
  count    = var.deploy_network ? 1 : 0
  provider = aws.management

  depends_on = [module.organizations]
}

module "networking" {
  count  = var.deploy_network ? 1 : 0
  source = "./modules/networking"

  providers = {
    aws.network  = aws.network
    aws.workload = aws.workload
  }

  name_prefix         = var.name_prefix
  workload_account_id = var.workload_account_id
  workload_vpc_cidr   = var.vpc_cidr_workload
  egress_vpc_cidr     = var.vpc_cidr_egress

  depends_on = [aws_ram_sharing_with_organization.this]
}
