terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = ">= 2.4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.5.1"
    }
  }
}


locals {
  prod = terraform.workspace == "prod"
}

resource "digitalocean_project" "project" {
  name        = local.prod ? "Production infrastructure" : "Staging infrastructure"
  description = local.prod ? "The production environment infrastructure for Carrot." : "The staging environment infrastructure for Carrot."
  environment = local.prod ? "Production" : "Staging"
  is_default  = !local.prod
}

resource "digitalocean_project_resources" "resources" {
  project = digitalocean_project.project.id
  resources = local.prod ? [
    digitalocean_domain.base.urn,
    digitalocean_kubernetes_cluster.main.urn,
    digitalocean_spaces_bucket.static_assets.urn,
    digitalocean_spaces_bucket.backups.0.urn
    ] : [
    digitalocean_domain.base.urn,
    digitalocean_kubernetes_cluster.main.urn,
    digitalocean_spaces_bucket.static_assets.urn,
  ]
}
