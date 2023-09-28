// ipfs
variable "ipfs_node_0_peer_id" {
  description = "An identifier for the first IPFS node in the cluster."
}
variable "ipfs_node_1_peer_id" {
  description = "An identifier for the second IPFS node in the cluster."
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
variable "ui_lib_subdomain" {
  description = "The subdomain from which the UI library documentation should be exposed (extends the base domain)."
}
variable "app_subdomain" {
  description = "The subdomain from which the main app should be exposed (extends the base domain)."
}
variable "documentation_subdomain" {
  description = "The subdomain from which the documentation portal should be exposed (extends the base domain)."
}
variable "teaser_subdomain" {
  description = "The subdomain from which the teaser page should be exposed (extends the base domain)."
}
variable "alpha_app_subdomain" {
  description = "The subdomain from which the alpha app should be exposed (extends the base domain)."
}
variable "staging_erc20_kpi_token_template_subdomain" {
  description = "The subdomain from which the staging version of the ERC20 KPI token template should be exposed (extends the base domain)."
}
variable "staging_defillama_oracle_template_subdomain" {
  description = "The subdomain from which the staging version of the DefiLlama oracle template should be exposed (extends the base domain)."
}

// k8s
variable "cluster_ingress_ip" {
  description = "The IP from which the services internal to the Kubernetes cluster can be accessed."
}
