locals {
  ipfs_gateway_domain         = "gateway.${var.base_api_domain}"
  pinning_proxy_domain        = "pinning-proxy.${var.base_api_domain}"
  grafana_dashboard_domain    = "grafana-dashboard.${var.base_api_domain}"
  defillama_answerer_domain   = "defillama-answerer.${var.base_api_domain}"
  defillama_answerer_api_port = 2223
}

resource "kubernetes_namespace" "api" {
  metadata {
    name = "api"
  }
}

