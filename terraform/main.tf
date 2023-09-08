terraform {
  required_providers {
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
}

provider "aws" {
  region = "us-east-1"
}

module "aws" {
  source = "./aws"
}

provider "digitalocean" {
  token = var.do_token
}

module "do" {
  source = "./do"

  do_token                                      = var.do_token
  cluster_ingress_ip                            = module.k8s.cluster_ingress_ip
  base_api_domain                               = var.base_api_domain
  aws_cloudfront_distribution_domain            = module.aws.cloudfront_distribution_domain
  aws_static_carrot_kpi_certificate_dns_records = module.aws.static_carrot_kpi_certificate_dns_records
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

module "k8s" {
  source = "./k8s"

  bootstrap_peer_id                   = var.bootstrap_peer_id
  bootstrap_peer_private_key          = var.bootstrap_peer_private_key
  cluster_secret                      = var.cluster_secret
  cluster_rest_api_user               = var.cluster_rest_api_user
  cluster_rest_api_password           = var.cluster_rest_api_password
  base_api_domain                     = var.base_api_domain
  ws_rpc_url_sepolia                  = var.ws_rpc_url_sepolia
  answerer_private_key_sepolia        = var.answerer_private_key_sepolia
  ws_rpc_url_gnosis                   = var.ws_rpc_url_gnosis
  answerer_private_key_gnosis         = var.answerer_private_key_gnosis
  ws_rpc_url_scroll_sepolia           = var.ws_rpc_url_scroll_sepolia
  answerer_private_key_scroll_sepolia = var.answerer_private_key_scroll_sepolia
  web3_storage_api_key                = var.web3_storage_api_key
  pinning_proxy_jwt_secret            = var.pinning_proxy_jwt_secret
  postgres_user                       = var.postgres_user
  postgres_password                   = var.postgres_password
  local                               = false
  postgres_storage_volume_size        = var.postgres_storage_volume_size
  ipfs_storage_volume_size            = var.ipfs_storage_volume_size
  cluster_storage_volume_size         = var.cluster_storage_volume_size
  persistent_volume_storage_class     = "do-block-storage-retain"
  loki_retention_period               = var.loki_retention_period
  grafana_storage_volume_size         = var.grafana_storage_volume_size
  loki_storage_volume_size            = var.loki_storage_volume_size
}
