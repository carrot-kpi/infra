provider "aws" {
  region  = "us-east-1"
  profile = terraform.workspace
}

provider "digitalocean" {
  token             = var.do_token
  spaces_access_id  = var.do_spaces_access_id
  spaces_secret_key = var.do_spaces_secret_key
}

module "aws" {
  source = "./modules/aws"

  base_domain = var.base_domain
}

module "do" {
  source = "./modules/do"

  // spaces
  log_retention_days = var.log_retention_days

  // aws
  data_bucket_cdn_dns_records = module.aws.data_bucket_cdn_dns_records
  data_bucket_cdn_domain      = module.aws.data_bucket_cdn_domain

  // ipfs
  # ipfs_node_0_peer_id = var.ipfs_node_0_peer_id
  # ipfs_node_1_peer_id = var.ipfs_node_1_peer_id

  // domains
  base_domain                                 = var.base_domain
  defillama_answerer_subdomain                = var.defillama_answerer_subdomain
  # ipfs_gateway_subdomain                      = var.ipfs_gateway_subdomain
  grafana_subdomain                           = var.grafana_subdomain
  kubernetes_dashboard_subdomain              = var.kubernetes_dashboard_subdomain
  data_manager_subdomain                      = var.data_manager_subdomain
  ui_lib_subdomain                            = var.ui_lib_subdomain
  app_subdomain                               = var.app_subdomain
  documentation_subdomain                     = var.documentation_subdomain
  teaser_subdomain                            = var.teaser_subdomain
  alpha_app_subdomain                         = var.alpha_app_subdomain
  staging_erc20_kpi_token_template_subdomain  = var.staging_erc20_kpi_token_template_subdomain
  staging_defillama_oracle_template_subdomain = var.staging_defillama_oracle_template_subdomain

  // misc
  cluster_ingress_ip = module.k8s.cluster_ingress_ip
}

provider "kubernetes" {
  host                   = module.do.k8s_cluster_credentials.endpoint
  token                  = module.do.k8s_cluster_credentials.token
  cluster_ca_certificate = module.do.k8s_cluster_credentials.certificate
}

provider "kubectl" {
  host                   = module.do.k8s_cluster_credentials.endpoint
  token                  = module.do.k8s_cluster_credentials.token
  cluster_ca_certificate = module.do.k8s_cluster_credentials.certificate
}

provider "helm" {
  kubernetes {
    host                   = module.do.k8s_cluster_credentials.endpoint
    token                  = module.do.k8s_cluster_credentials.token
    cluster_ca_certificate = module.do.k8s_cluster_credentials.certificate
  }
}

module "k8s" {
  source = "./modules/k8s"

  // constants
  persistent_volume_storage_class = "do-block-storage-retain"
  local                           = false

  // do
  do_spaces_access_id  = var.do_spaces_access_id
  do_spaces_secret_key = var.do_spaces_secret_key

  // domains
  base_domain                    = var.base_domain
  data_cdn_domain                = module.aws.data_bucket_cdn_domain
  defillama_answerer_subdomain   = var.defillama_answerer_subdomain
  # ipfs_gateway_subdomain         = var.ipfs_gateway_subdomain
  grafana_subdomain              = var.grafana_subdomain
  kubernetes_dashboard_subdomain = var.kubernetes_dashboard_subdomain
  data_manager_subdomain         = var.data_manager_subdomain

  // ipfs cluster
  # ipfs_cluster_bootstrap_peer_id               = var.ipfs_cluster_bootstrap_peer_id
  # ipfs_cluster_bootstrap_peer_private_key      = var.ipfs_cluster_bootstrap_peer_private_key
  # ipfs_cluster_secret                          = var.ipfs_cluster_secret
  # ipfs_cluster_rest_api_basic_auth_credentials = var.ipfs_cluster_rest_api_basic_auth_credentials
  # ipfs_cluster_storage_volume_size             = var.ipfs_cluster_storage_volume_size

  // ipfs
  # ipfs_storage_volume_size     = var.ipfs_storage_volume_size
  # ipfs_node_0_peer_id          = var.ipfs_node_0_peer_id
  # ipfs_node_0_peer_private_key = var.ipfs_node_0_peer_private_key
  # ipfs_node_1_peer_id          = var.ipfs_node_1_peer_id
  # ipfs_node_1_peer_private_key = var.ipfs_node_1_peer_private_key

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
  loki_digitalocean_log_chunks_bucket_data = module.do.log_chunks_bucket_data
  loki_digitalocean_logs_ruler_bucket_data = module.do.logs_ruler_bucket_data
  loki_digitalocean_logs_admin_bucket_data = module.do.logs_admin_bucket_data

  // prometheus
  prometheus_retention_period    = var.prometheus_retention_period
  prometheus_storage_volume_size = var.prometheus_storage_volume_size

  // velero
  velero_digitalocean_backups_bucket_data = module.do.backups_bucket_data

  // rpcs
  rpc_url_sepolia        = var.rpc_url_sepolia
  rpc_url_gnosis         = var.rpc_url_gnosis
  rpc_url_scroll_sepolia = var.rpc_url_scroll_sepolia
  rpc_url_polygon_mumbai = var.rpc_url_polygon_mumbai

  // ipfs pinner
  ipfs_pinner_data_manager_api_key = var.ipfs_pinner_data_manager_api_key

  // defillama answerer
  answerer_private_key_sepolia        = var.answerer_private_key_sepolia
  answerer_private_key_gnosis         = var.answerer_private_key_gnosis
  answerer_private_key_scroll_sepolia = var.answerer_private_key_scroll_sepolia
  answerer_private_key_polygon_mumbai = var.answerer_private_key_polygon_mumbai
  answerer_ipfs_gateway_endpoint      = var.answerer_ipfs_gateway_endpoint
  answerer_data_manager_api_key       = var.answerer_data_manager_api_key

  // data manager
  data_manager_jwt_secret            = var.data_manager_jwt_secret
  data_manager_w3up_principal_key    = var.data_manager_w3up_principal_key
  data_manager_w3up_delegation_proof = var.data_manager_w3up_delegation_proof
  data_manager_data_bucket_data      = module.aws.data_bucket_data
  data_manager_iam_access_key        = var.data_manager_iam_access_key
  data_manager_iam_secret_access_key = var.data_manager_iam_secret_access_key
}

output "backups_enabled" {
  description = "Whether backups will be enabled or not."
  value       = module.do.backups_bucket_data != null
}
