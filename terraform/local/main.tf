provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = "minikube"
}

provider "helm" {
  kubernetes {
    config_path    = "~/.kube/config"
    config_context = "minikube"
  }
}

module "k8s" {
  source = "../k8s"

  bootstrap_peer_id                   = var.bootstrap_peer_id
  bootstrap_peer_private_key          = var.bootstrap_peer_private_key
  cluster_secret                      = var.cluster_secret
  cluster_rest_api_user               = var.cluster_rest_api_user
  cluster_rest_api_password           = var.cluster_rest_api_password
  base_api_domain                     = "carrot-kpi.local"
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
  local                               = true
  postgres_storage_volume_size        = var.postgres_storage_volume_size
  ipfs_storage_volume_size            = var.ipfs_storage_volume_size
  cluster_storage_volume_size         = var.cluster_storage_volume_size
  persistent_volume_storage_class     = "standard"
  loki_storage_volume_size            = var.loki_storage_volume_size
  loki_retention_period               = var.loki_retention_period
  grafana_storage_volume_size         = var.grafana_storage_volume_size
}
