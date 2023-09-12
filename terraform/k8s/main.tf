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

resource "helm_release" "nginx_ingress" {
  name       = "nginx-ingress"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  namespace  = kubernetes_namespace.api.metadata.0.name

  values = [
    file("${path.module}/charts/nginx-ingress-values.yaml")
  ]
}

