// do
variable "do_token" {}
variable "do_spaces_access_id" {}
variable "do_spaces_secret_key" {}

// ipfs cluster
variable "ipfs_cluster_bootstrap_peer_id" {}
variable "ipfs_cluster_bootstrap_peer_private_key" {}
variable "ipfs_cluster_secret" {}
variable "ipfs_cluster_rest_api_basic_auth_credentials" {}
variable "ipfs_cluster_storage_volume_size" {
  default = "3Gi"
}

// ipfs shared
variable "ipfs_storage_volume_size" {
  default = "10Gi"
}

// ipfs node 0
variable "ipfs_node_0_peer_id" {}
variable "ipfs_node_0_peer_private_key" {}

// ipfs node 1
variable "ipfs_node_1_peer_id" {}
variable "ipfs_node_1_peer_private_key" {}

// postgres
variable "postgres_user" {}
variable "postgres_password" {}
variable "postgres_storage_volume_size" {
  default = "500M"
}

// grafana
variable "grafana_storage_volume_size" {}
variable "grafana_telegram_contact_point_chat_id" {}
variable "grafana_telegram_contact_point_bot_token" {}

// loki
variable "loki_retention_period" {}
variable "loki_storage_volume_size" {}

// prometheus
variable "prometheus_retention_period" {
  default = "7d"
}
variable "prometheus_storage_volume_size" {
  default = "1Gi"
}

// ws rpcs
variable "ws_rpc_url_sepolia" {}
variable "ws_rpc_url_gnosis" {}
variable "ws_rpc_url_scroll_sepolia" {}

// defillama answerer
variable "answerer_private_key_sepolia" {}
variable "answerer_private_key_gnosis" {}
variable "answerer_private_key_scroll_sepolia" {}

// pinning proxy
variable "pinning_proxy_jwt_secret" {}

// misc
variable "web3_storage_api_key" {}
variable "base_api_domain" {}
