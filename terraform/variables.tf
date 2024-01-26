// do
variable "do_token" {
  type        = string
  sensitive   = true
  description = "The auth token that will be used to create resources on DigitalOcean. This can be created from a DigitalOcean account's control panel."
}
variable "do_spaces_access_id" {
  type        = string
  sensitive   = true
  description = "The access id token that will be used to create Spaces resources on DigitalOcean. This can be created from a DigitalOcean account's control panel."
}
variable "do_spaces_secret_key" {
  type        = string
  sensitive   = true
  description = "The secret key that will be used to create Spaces resources on DigitalOcean. This can be created from a DigitalOcean account's control panel."
}
variable "log_retention_days" {
  type        = number
  description = "The maximum amount of days for which application logs are retained before being deleted."
}

// domains
variable "base_domain" {
  type        = string
  description = "The base domain from which the user facing services will be accessible on the internet through subdomains."
}
variable "defillama_answerer_subdomain" {
  type        = string
  description = "The subdomain from which the DefiLlama answerer's API should be exposed (extends the base domain)."
}
# variable "ipfs_gateway_subdomain" {
#   type        = string
#   description = "The subdomain from which the IPFS gateway should be exposed (extends the base domain)."
# }
variable "grafana_subdomain" {
  type        = string
  description = "The subdomain from which the Grafana dashoboard should be exposed (extends the base domain)."
}
variable "kubernetes_dashboard_subdomain" {
  type        = string
  description = "The subdomain from which the Kuberneted dashoboard should be exposed (extends the base domain)."
}
variable "data_manager_subdomain" {
  type        = string
  description = "The subdomain from which the data manager's API should be exposed (extends the base domain)."
}
variable "ui_lib_subdomain" {
  type        = string
  description = "The subdomain from which the UI library documentation should be exposed (extends the base domain)."
}
variable "app_subdomain" {
  type        = string
  description = "The subdomain from which the main app should be exposed (extends the base domain)."
}
variable "documentation_subdomain" {
  type        = string
  description = "The subdomain from which the documentation portal should be exposed (extends the base domain)."
}
variable "teaser_subdomain" {
  type        = string
  description = "The subdomain from which the teaser page should be exposed (extends the base domain)."
}
variable "alpha_app_subdomain" {
  type        = string
  description = "The subdomain from which the alpha app should be exposed (extends the base domain)."
}
variable "staging_erc20_kpi_token_template_subdomain" {
  type        = string
  description = "The subdomain from which the staging version of the ERC20 KPI token template should be exposed (extends the base domain)."
}
variable "staging_defillama_oracle_template_subdomain" {
  type        = string
  description = "The subdomain from which the staging version of the DefiLlama oracle template should be exposed (extends the base domain)."
}

// ipfs cluster
# variable "ipfs_cluster_bootstrap_peer_id" {
#   type        = string
#   description = "The peer id for the IPFS cluster bootstrap node. See how to derive this value by checking out the [generating ipfs keys](#generating-ipfs-keys) section below."
# }
# variable "ipfs_cluster_bootstrap_peer_private_key" {
#   type        = string
#   sensitive   = true
#   description = "The private key for the IPFS cluster bootstrap node. See how to derive this value by checking out the [generating ipfs keys](#generating-ipfs-keys) section below."
# }
# variable "ipfs_cluster_secret" {
#   type        = string
#   sensitive   = true
#   description = "The secret used by all peers in the IPFS cluster to communicate among themselves. See the [generating secure secrets](#generating-secure-secrets) section."
# }
# variable "ipfs_cluster_rest_api_basic_auth_credentials" {
#   type        = string
#   sensitive   = true
#   description = "Basic auth credentials used to authenticate use of the IPFS cluster REST API. See the [generating secure secrets](#generating-secure-secrets) section."
# }
# variable "ipfs_cluster_storage_volume_size" {
#   type        = string
#   description = "The size of the cluster sidecar storage volume to assign to each IPFS node in the cluster."
# }

// ipfs shared
# variable "ipfs_storage_volume_size" {
#   type        = string
#   description = "The size of the Kubo (Go IPFS node) storage volume to assign to each IPFS node in the cluster."
# }

// ipfs node 0
# variable "ipfs_node_0_peer_id" {
#   type        = string
#   description = "An identifier for the first IPFS node in the cluster."
# }
# variable "ipfs_node_0_peer_private_key" {
#   type        = string
#   sensitive   = true
#   description = "The peer private key for the first IPFS node in the cluster. This must be a base64-encoded private key you have generated with `ipfs-key` following the short guide below in the readme. Make sure this and `ipfs_node_0_peer_id` are set consistently."
# }

// ipfs node 1
# variable "ipfs_node_1_peer_id" {
#   type        = string
#   description = "An identifier for the second IPFS node in the cluster."
# }
# variable "ipfs_node_1_peer_private_key" {
#   type        = string
#   sensitive   = true
#   description = "The peer private key for the second IPFS node in the cluster. This must be a base64-encoded private key you have generated with `ipfs-key` following the short guide below in the readme. Make sure this and `ipfs_node_1_peer_id` are set consistently."
# }

// postgres
variable "postgres_user" {
  type        = string
  description = "A string that can be used as the Postgres user"
}
variable "postgres_password" {
  type        = string
  sensitive   = true
  description = "A string that can be used as the Postgres user password. See the [generating secure secrets](#generating-secure-secrets) section."
}
variable "postgres_storage_volume_size" {
  type        = string
  description = "The size of the Postgres storage volume."
}

// grafana
variable "grafana_storage_volume_size" {
  type        = string
  description = "The size of the storage volume to assign to the Grafana instance (to store custom dashboards, alerts, and such)."
}
variable "grafana_telegram_contact_point_chat_id" {
  type        = string
  description = "The chat id that the Telegram contact point should send alert messages to."
}
variable "grafana_telegram_contact_point_bot_token" {
  type        = string
  sensitive   = true
  description = "The Telegram bot token for the contact point."
}

// loki
variable "loki_storage_volume_size" {
  type        = string
  description = "The size of the storage volume to assign to the Loki instance"
}

// prometheus
variable "prometheus_retention_period" {
  type        = string
  description = "The maximum time for which logs stored by Prometheus are retained before being deleted."
}
variable "prometheus_storage_volume_size" {
  type        = string
  description = "The size of the storage volume to assign to the prometheus instance."
}

// rpcs
variable "rpc_url_sepolia" {
  type        = string
  description = "A RPC URL to index contract events on Sepolia (needed by the IPFS pinner and DefiLlama answerer)."
}
variable "rpc_url_gnosis" {
  type        = string
  description = "A RPC URL to index contract events on Gnosis (needed by the IPFS pinner and DefiLlama answerer)."
}
variable "rpc_url_scroll_sepolia" {
  type        = string
  description = "A RPC URL to index contract events on Scroll Sepolia (needed by the IPFS pinner and DefiLlama answerer)."
}
variable "rpc_url_polygon_mumbai" {
  description = "A RPC URL to index contract events on Polygon Mumbai (needed by the IPFS pinner and DefiLlama answerer)."
}

// ipfs pinner
variable "ipfs_pinner_data_manager_api_key" {
  type        = string
  sensitive   = true
  description = "A `data-manager` API key to let the IPFS pinner persist data through the service."
}

// defillama answerer
variable "answerer_private_key_sepolia" {
  type        = string
  sensitive   = true
  description = "A private key that the DefiLlama oracle answerer will use to post transactions on Sepolia. The private key should give access to a funded account."
}
variable "answerer_private_key_gnosis" {
  type        = string
  sensitive   = true
  description = "A private key that the DefiLlama oracle answerer will use to post transactions on Gnosis. The private key should give access to a funded account."
}
variable "answerer_private_key_scroll_sepolia" {
  type        = string
  sensitive   = true
  description = "A private key that the DefiLlama oracle answerer will use to post transactions on Scroll Sepolia. The private key should give access to a funded account."
}
variable "answerer_private_key_polygon_mumbai" {
  type        = string
  sensitive   = false
  description = "A private key that the DefiLlama oracle answerer will use to post transactions on Polygon Mumbai. The private key should give access to a funded account."
}
variable "answerer_ipfs_gateway_endpoint" {
  type        = string
  sensitive   = false
  description = "An IPFS gateway URL that the DefiLlama oracle answerer will use to fetch data from IPFS."
}
variable "answerer_data_manager_api_key" {
  type        = string
  sensitive   = true
  description = "A `data-manager` API key to let the DefiLlama answerer persist data through the service."
}

// data manager
variable "data_manager_jwt_secret" {
  type        = string
  sensitive   = true
  description = "A random value used to issue and check JWT tokens for the data manager API. See the [generating secure secrets](#generating-secure-secrets) section."
}
variable "data_manager_w3up_principal_key" {
  type        = string
  sensitive   = true
  description = "A private key identifying a principal that has been delegated store/upload capabilities on a web3.storage space. To get this value check out [this](https://github.com/web3-storage/w3up/tree/main/packages/w3up-client#bringing-your-own-agent-and-delegation) documentation snippet from the w3up team."
}
variable "data_manager_w3up_delegation_proof" {
  type        = string
  sensitive   = true
  description = "A Base64-encoded proof that proves that a web3.storage space owner has delegated upload/store capabilities to the principal identified by the `w3up_principal_key` above. To get this value check out [this](https://github.com/web3-storage/w3up/tree/main/packages/w3up-client#bringing-your-own-agent-and-delegation) documentation snippet from the w3up team."
}
variable "data_manager_iam_access_key" {
  type        = string
  sensitive   = true
  description = "An AWS access key that gives access to the `data-manager` AWS account that has authorization to perform actions on the AWS data bucket."
}
variable "data_manager_iam_secret_access_key" {
  type        = string
  sensitive   = true
  description = "An AWS secret access key that gives access to the `data-manager` AWS account that has authorization to perform actions on the AWS data bucket."
}

