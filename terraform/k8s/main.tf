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

data "kubernetes_service_v1" "ipfs_node_0_swarm" {
  metadata {
    name      = kubernetes_service_v1.ipfs_node_0_swarm.metadata.0.name
    namespace = kubernetes_namespace.api.metadata.0.name
  }
}

data "kubernetes_service_v1" "ipfs_node_1_swarm" {
  metadata {
    name      = kubernetes_service_v1.ipfs_node_1_swarm.metadata.0.name
    namespace = kubernetes_namespace.api.metadata.0.name
  }
}

resource "kubernetes_config_map" "ipfs_init_scripts" {
  metadata {
    name      = "ipfs-init-scripts"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    "init-kubo.sh" = templatefile("${path.module}/scripts/init-kubo.sh", {
      node_0_ip = data.kubernetes_service_v1.ipfs_node_0_swarm.status.0.load_balancer.0.ingress.0.ip
      node_1_ip = data.kubernetes_service_v1.ipfs_node_1_swarm.status.0.load_balancer.0.ingress.0.ip
    })
    "init-cluster.sh" = file("${path.module}/scripts/init-cluster.sh")
  }
}
