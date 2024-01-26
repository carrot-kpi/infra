terraform {
  required_version = "1.5.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.33.0"
    }
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = ">= 2.4.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.9.0"
    }
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = ">= 1.14.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.9.0"
    }
  }

  backend "s3" {
    shared_credentials_file     = "~/.digitalocean/credentials"
    endpoint                    = "https://nyc3.digitaloceanspaces.com"
    region                      = "us-east-1" # unused, but necessary
    bucket                      = "carrot-tf-state"
    workspace_key_prefix        = ""
    key                         = "terraform.tfstate"
    skip_credentials_validation = true
  }
}
