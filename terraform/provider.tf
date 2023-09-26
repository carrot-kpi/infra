provider "aws" {
  region = "us-east-1"
}

provider "digitalocean" {
  token             = var.do_token
  spaces_access_id  = var.do_spaces_access_id
  spaces_secret_key = var.do_spaces_secret_key
}

provider "kubernetes" {
  host                   = module.do.k8s_cluster_endpoint
  token                  = module.do.k8s_cluster_token
  cluster_ca_certificate = module.do.k8s_cluster_certificate
}

provider "kubectl" {
  host                   = module.do.k8s_cluster_endpoint
  token                  = module.do.k8s_cluster_token
  cluster_ca_certificate = module.do.k8s_cluster_certificate
}

provider "helm" {
  kubernetes {
    host                   = module.do.k8s_cluster_endpoint
    token                  = module.do.k8s_cluster_token
    cluster_ca_certificate = module.do.k8s_cluster_certificate
  }
}
