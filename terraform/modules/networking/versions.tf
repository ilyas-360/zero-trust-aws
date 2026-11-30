terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      configuration_aliases = [aws.network, aws.workload]
    }
    time = {
      source = "hashicorp/time"
    }
  }
}
