variable "do_token" {}

variable "bootstrap_peer_id" {}

variable "bootstrap_peer_private_key" {}

variable "cluster_secret" {}

variable "cluster_rest_api_user" {}

variable "cluster_rest_api_password" {}

variable "base_api_domain" {}

variable "ws_rpc_url_sepolia" {}

variable "answerer_private_key_sepolia" {}

variable "ws_rpc_url_gnosis" {}

variable "answerer_private_key_gnosis" {}

variable "ws_rpc_url_scroll_sepolia" {}

variable "answerer_private_key_scroll_sepolia" {}

variable "web3_storage_api_key" {}

variable "pinning_proxy_jwt_secret" {}

variable "postgres_user" {}

variable "postgres_password" {}

variable "loki_retention_period" {}

variable "loki_storage_volume_size" {}

variable "grafana_storage_volume_size" {}

variable "grafana_telegram_contact_point_chat_id" {}

variable "grafana_telegram_contact_point_bot_token" {}

variable "postgres_storage_volume_size" {
  default = "500M"
}

variable "ipfs_storage_volume_size" {
  default = "10Gi"
}

variable "cluster_storage_volume_size" {
  default = "3Gi"
}

variable "prometheus_retention_period" {
  default = "7d"
}

variable "prometheus_storage_volume_size" {
  default = "1Gi"
}