terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.33.0"
    }
  }
}

locals {
  prod    = terraform.workspace == "prod"
  staging = terraform.workspace == "staging"
}
