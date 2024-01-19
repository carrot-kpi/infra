module "k8s" {
  source = "../modules/k8s"

  // constants
  persistent_volume_storage_class = "standard"
  local                           = true
  do_spaces_access_id             = ""
  do_spaces_secret_key            = ""

  // domains
  base_domain                    = var.base_domain
  defillama_answerer_subdomain   = var.defillama_answerer_subdomain
  ipfs_gateway_subdomain         = var.ipfs_gateway_subdomain
  grafana_subdomain              = var.grafana_subdomain
  kubernetes_dashboard_subdomain = var.kubernetes_dashboard_subdomain
  data_uploader_subdomain        = var.data_uploader_subdomain

  // ipfs cluster
  ipfs_cluster_bootstrap_peer_id               = var.ipfs_cluster_bootstrap_peer_id
  ipfs_cluster_bootstrap_peer_private_key      = var.ipfs_cluster_bootstrap_peer_private_key
  ipfs_cluster_secret                          = var.ipfs_cluster_secret
  ipfs_cluster_rest_api_basic_auth_credentials = var.ipfs_cluster_rest_api_basic_auth_credentials
  ipfs_cluster_storage_volume_size             = var.ipfs_cluster_storage_volume_size

  // ipfs
  ipfs_storage_volume_size     = var.ipfs_storage_volume_size
  ipfs_node_0_peer_id          = var.ipfs_node_0_peer_id
  ipfs_node_0_peer_private_key = var.ipfs_node_0_peer_private_key
  ipfs_node_1_peer_id          = var.ipfs_node_1_peer_id
  ipfs_node_1_peer_private_key = var.ipfs_node_1_peer_private_key

  // postgres
  postgres_user                = var.postgres_user
  postgres_password            = var.postgres_password
  postgres_storage_volume_size = var.postgres_storage_volume_size

  // grafana
  grafana_telegram_contact_point_chat_id   = var.grafana_telegram_contact_point_chat_id
  grafana_telegram_contact_point_bot_token = var.grafana_telegram_contact_point_bot_token
  grafana_storage_volume_size              = var.grafana_storage_volume_size

  // loki
  loki_storage_volume_size                 = var.loki_storage_volume_size
  loki_digitalocean_log_chunks_bucket_data = { endpoint = "foo", name = "foo", region = "foo" }
  loki_digitalocean_logs_ruler_bucket_data = { endpoint = "foo", name = "foo", region = "foo" }
  loki_digitalocean_logs_admin_bucket_data = { endpoint = "foo", name = "foo", region = "foo" }

  // prometheus
  prometheus_retention_period    = var.prometheus_retention_period
  prometheus_storage_volume_size = var.prometheus_storage_volume_size

  // rpcs
  rpc_url_sepolia        = var.rpc_url_sepolia
  rpc_url_gnosis         = var.rpc_url_gnosis
  rpc_url_scroll_sepolia = var.rpc_url_scroll_sepolia
  rpc_url_polygon_mumbai = var.rpc_url_polygon_mumbai

  // defillama answerer
  answerer_private_key_sepolia        = var.answerer_private_key_sepolia
  answerer_private_key_gnosis         = var.answerer_private_key_gnosis
  answerer_private_key_scroll_sepolia = var.answerer_private_key_scroll_sepolia
  answerer_private_key_polygon_mumbai = var.answerer_private_key_polygon_mumbai

  // data uploader
  data_uploader_jwt_secret            = var.data_uploader_jwt_secret
  data_uploader_w3up_principal_key    = var.data_uploader_w3up_principal_key
  data_uploader_w3up_delegation_proof = var.data_uploader_w3up_delegation_proof
  // s3 uploads will fail locally but it's fine
  data_uploader_digitalocean_data_bucket_data = {
    name : "test",
    region : "nyc"
    endpoint : "https://foo.bar"
  }

  // misc
  ipfs_pinner_web3_storage_api_key        = var.ipfs_pinner_web3_storage_api_key
  defillama_answerer_web3_storage_api_key = var.defillama_answerer_web3_storage_api_key
}
