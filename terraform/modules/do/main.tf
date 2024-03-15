terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = ">= 2.4.0"
    }
  }
}


locals {
  prod    = terraform.workspace == "prod"
  staging = terraform.workspace == "staging"
}

resource "digitalocean_project" "project" {
  name        = local.prod ? "Production infrastructure" : local.staging ? "Staging infrastructure" : "Development infrastructure"
  description = local.prod ? "The production environment infrastructure for Carrot." : local.staging ? "The staging environment infrastructure for Carrot." : "The development environment infrastructure for Carrot"
  environment = local.prod ? "Production" : local.staging ? "Staging" : "Development"
  is_default  = !local.prod && !local.staging
}

resource "digitalocean_project_resources" "resources" {
  project = digitalocean_project.project.id
  resources = local.prod ? [
    digitalocean_kubernetes_cluster.main.urn,
    digitalocean_spaces_bucket.static_assets.urn,
    digitalocean_spaces_bucket.backups.0.urn,
    digitalocean_spaces_bucket.log_chunks.urn,
    digitalocean_spaces_bucket.logs_ruler.urn,
    digitalocean_spaces_bucket.logs_admin.urn
    ] : [
    digitalocean_kubernetes_cluster.main.urn,
    digitalocean_spaces_bucket.static_assets.urn,
    digitalocean_spaces_bucket.log_chunks.urn,
    digitalocean_spaces_bucket.logs_ruler.urn,
    digitalocean_spaces_bucket.logs_admin.urn
  ]
}

resource "digitalocean_project" "commons" {
  name        = "Commmon infrastructure"
  description = "Common resources shared among all the environments."
  environment = "Production"
}

resource "digitalocean_project_resources" "commons" {
  project   = digitalocean_project.commons.id
  resources = [digitalocean_domain.base.urn]
}
