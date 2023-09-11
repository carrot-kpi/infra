data "kubernetes_ingress_v1" "pinning_proxy" {
  metadata {
    name      = kubernetes_ingress_v1.pinning_proxy.metadata.0.name
    namespace = kubernetes_namespace.api.metadata.0.name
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

resource "kubernetes_ingress_v1" "ipfs_gateway" {
  wait_for_load_balancer = true
  metadata {
    name      = "ipfs-gateway"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "kubernetes.io/ingress.class"                       = "nginx"
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 50
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    tls {
      hosts       = [local.ipfs_gateway_domain]
      secret_name = "ipfs-gateway-ingress-tls"
    }
    rule {
      host = local.ipfs_gateway_domain
      http {
        path {
          path      = "/ipfs"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.ipfs_node.metadata.0.name
              port {
                number = 8080
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.nginx_ingress,
    helm_release.cert_manager,
    kubectl_manifest.letsencrypt_issuer
  ]
}

resource "kubernetes_ingress_v1" "pinning_proxy" {
  wait_for_load_balancer = true
  metadata {
    name      = "pinning-proxy"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "kubernetes.io/ingress.class"                       = "nginx"
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 20
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    tls {
      hosts       = [local.pinning_proxy_domain]
      secret_name = "pinning-proxy-ingress-tls"
    }
    rule {
      host = local.pinning_proxy_domain
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.pinning_proxy.metadata.0.name
              port {
                number = 2222
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.nginx_ingress,
    helm_release.cert_manager,
    kubectl_manifest.letsencrypt_issuer
  ]
}

resource "kubernetes_ingress_v1" "grafana_dashboard" {
  wait_for_load_balancer = true
  metadata {
    name      = "grafana-dashboard"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "kubernetes.io/ingress.class"                       = "nginx"
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 50
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    tls {
      hosts       = [local.grafana_dashboard_domain]
      secret_name = "grafana-dashboard-ingress-tls"
    }
    rule {
      host = local.grafana_dashboard_domain
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = helm_release.grafana.name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.nginx_ingress,
    helm_release.cert_manager,
    helm_release.grafana,
    kubectl_manifest.letsencrypt_issuer
  ]
}

resource "kubernetes_ingress_v1" "defillama_answerer" {
  wait_for_load_balancer = true
  metadata {
    name      = "defillama-answerer"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "kubernetes.io/ingress.class"                       = "nginx"
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 20
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    tls {
      hosts       = [local.defillama_answerer_domain]
      secret_name = "defillama-answerer-ingress-tls"
    }
    rule {
      host = local.defillama_answerer_domain
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.defillama_answerer.metadata.0.name
              port {
                number = local.defillama_answerer_api_port
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.nginx_ingress,
    helm_release.cert_manager,
    kubectl_manifest.letsencrypt_issuer
  ]
}
