resource "kubernetes_namespace" "api" {
  metadata {
    name = "api"
  }
}

locals {
  prod = terraform.workspace == "prod"
  staging = terraform.workspace == "staging"
}
