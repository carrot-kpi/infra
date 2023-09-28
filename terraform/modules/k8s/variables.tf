// do
variable "do_token" {
  description = "The auth token that will be used to create resources on DigitalOcean. This can be created from a DigitalOcean account's control panel."
}
variable "do_spaces_access_id" {
  description = "The access id token that will be used to create Spaces resources on DigitalOcean. This can be created from a DigitalOcean account's control panel."
}
variable "do_spaces_secret_key" {
  description = "The secret key that will be used to create Spaces resources on DigitalOcean. This can be created from a DigitalOcean account's control panel."
}

// domains
variable "base_domain" {
  description = "The base domain from which the user facing -services will be accessible on the internet through subdomains."
}
variable "defillama_answerer_subdomain" {
  description = "The subdomain from which the DefiLlama answerer's API should be exposed (extends the base domain)."
}
variable "ipfs_gateway_subdomain" {
  description = "The subdomain from which the IPFS gateway should be exposed (extends the base domain)."
}
variable "grafana_subdomain" {
  description = "The subdomain from which the Grafana dashoboard should be exposed (extends the base domain)."
}
variable "pinning_proxy_subdomain" {
  description = "The subdomain from which the pinning proxy's API should be exposed (extends the base domain)."
}

// ipfs cluster
variable "ipfs_cluster_bootstrap_peer_id" {
  description = "The peer id for the IPFS cluster bootstrap node. This can be generated using `ipfs-key`, through the process described below in the readme."
}
variable "ipfs_cluster_bootstrap_peer_private_key" {
  description = "The private key for the IPFS cluster bootstrap node. This can be generated using `ipfs-key`, through the process described below in the readme."
}
variable "ipfs_cluster_secret" {
  description = "The secret used by all peers in the IPFS cluster to communicate among themselves. A reasonably secure value can be generated using the following command: `od -vN 32 -An -tx1 /dev/urandom | tr -d ' \n'`"
}
variable "ipfs_cluster_rest_api_basic_auth_credentials" {
  description = "Basic auth credentials used to authenticate use of the IPFS cluster REST API. A reasonably secure value for the password can be generated using `od -vN 64 -An -tx1 /dev/urandom | tr -d ' \n'`"
}
variable "ipfs_cluster_storage_volume_size" {
  description = "The size of the cluster sidecar storage volume to assign to each IPFS node in the cluster."
}

// ipfs shared
variable "ipfs_storage_volume_size" {
  description = "The size of the Kubo (Go IPFS node) storage volume to assign to each IPFS node in the cluster."
}

// ipfs node 0
variable "ipfs_node_0_peer_id" {
  description = "An identifier for the first IPFS node in the cluster."
}
variable "ipfs_node_0_peer_private_key" {
  description = "The peer private key for the first IPFS node in the cluster. This must be a base64-encoded private key you have generated with `ipfs-key` following the short guide below in the readme. Make sure this and `ipfs_node_0_peer_id` are set consistently."
}

// ipfs node 1
variable "ipfs_node_1_peer_id" {
  description = "An identifier for the second IPFS node in the cluster."
}
variable "ipfs_node_1_peer_private_key" {
  description = "The peer private key for the second IPFS node in the cluster. This must be a base64-encoded private key you have generated with `ipfs-key` following the short guide below in the readme. Make sure this and `ipfs_node_1_peer_id` are set consistently."
}


// postgres
variable "postgres_user" {
  description = "A string that can be used as the Postgres user"
}
variable "postgres_password" {
  description = "a string that can be used as the Postgres user password. A reasonably secure value can be generated using the command `od -vN 32 -An -tx1 /dev/urandom | tr -d ' \n'`."
}
variable "postgres_storage_volume_size" {
  description = "The size of the Postgres storage volume."
}

// grafana
variable "grafana_storage_volume_size" {
  description = "The size of the storage volume to assign to the Grafana instance (to store custom dashboards, alerts, and such)."
}
variable "grafana_telegram_contact_point_chat_id" {
  description = "The chat id that the Telegram contact point should send alert messages to."
}
variable "grafana_telegram_contact_point_bot_token" {
  description = "The Telegram bot token for the contact point."
}

// loki
variable "loki_retention_period" {
  description = "The maximum time for which logs stored by Loki are retained before being deleted."
}
variable "loki_storage_volume_size" {
  description = "The size of the storage volume to assign to the Loki instance"
}

// prometheus
variable "prometheus_retention_period" {
  description = "The maximum time for which logs stored by Prometheus are retained before being deleted."
}
variable "prometheus_storage_volume_size" {
  description = "The size of the storage volume to assign to the prometheus instance."
}

// ws rpcs
variable "ws_rpc_url_sepolia" {
  description = "A websocket RPC URL to index contract events on Sepolia (needed by the IPFS pinner and DefiLlama answerer)."
}
variable "ws_rpc_url_gnosis" {
  description = "A websocket RPC URL to index contract events on Gnosis (needed by the IPFS pinner and DefiLlama answerer)."
}
variable "ws_rpc_url_scroll_sepolia" {
  description = "A websocket RPC URL to index contract events on Scroll Sepolia (needed by the IPFS pinner and DefiLlama answerer)."
}

// defillama answerer
variable "answerer_private_key_sepolia" {
  description = "A private key that the DefiLlama oracle answerer will use to post transactions on Sepolia. The private key should give access to a funded account."
}
variable "answerer_private_key_gnosis" {
  description = "A private key that the DefiLlama oracle answerer will use to post transactions on Gnosis. The private key should give access to a funded account."
}
variable "answerer_private_key_scroll_sepolia" {
  description = "A private key that the DefiLlama oracle answerer will use to post transactions on Scroll Sepolia. The private key should give access to a funded account."
}

// pinning proxy
variable "pinning_proxy_jwt_secret" {
  description = "A random value used to issue and check JWT tokens for the pinning proxy API. A reasonably secure value can be generated using `od -vN 32 -An -tx1 /dev/urandom | tr -d ' \n'`."
}

// misc
variable "web3_storage_api_key" {
  description = "A web3.storage API key to let IPFS based apps back up data on Filecoin through web3.storage."
}
variable "persistent_volume_storage_class" {
  description = "The storage class to use for persistent volumes."
}
variable "local" {
  description = "Whether this deployment of the Kubernetes cluster is performed locally or not."
}

// velero
variable "velero_digitalocean_backups_bucket" {
  description = "A DigitalOcean bucket object that will be used to store Velero backups."
  default     = null
}
