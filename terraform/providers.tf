provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "zero-trust-aws"
      ManagedBy = "Terraform"
      Scope     = "portfolio-demo"
    }
  }
}
