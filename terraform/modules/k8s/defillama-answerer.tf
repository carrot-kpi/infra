locals {
  defillama_answerer_domain   = local.prod ? "${var.defillama_answerer_subdomain}.api.${var.base_domain}" : "${var.defillama_answerer_subdomain}.api.staging.${var.base_domain}"
  defillama_answerer_api_port = 2223
}

resource "kubernetes_deployment" "defillama_answerer" {
  metadata {
    name      = "defillama-answerer"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector {
      match_labels = {
        app = "defillama-answerer"
      }
    }
    template {
      metadata {
        labels = {
          app               = "defillama-answerer"
          indexable_logs    = true
          indexable_metrics = true
        }
      }
      spec {
        container {
          name              = "defillama-answerer"
          image             = "luzzif/carrot-kpi-defillama-answerer:v0.12.0"
          image_pull_policy = "IfNotPresent"
          env {
            name  = "CONFIG_PATH"
            value = "/custom/config.yaml"
          }
          volume_mount {
            name       = "defillama-answerer-config"
            mount_path = "/custom"
          }
          port {
            name           = "api"
            protocol       = "TCP"
            container_port = local.defillama_answerer_api_port
          }
          liveness_probe {
            tcp_socket {
              port = "api"
            }
            initial_delay_seconds = 5
            timeout_seconds       = 5
            period_seconds        = 15
          }
        }
        volume {
          name = "defillama-answerer-config"
          secret {
            secret_name = "defillama-answerer-config"
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "defillama_answerer" {
  metadata {
    name      = "defillama-answerer"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector = {
      app = "defillama-answerer"
    }
    port {
      name        = "api"
      port        = local.defillama_answerer_api_port
      protocol    = "TCP"
      target_port = "api"
    }
  }
}

resource "kubernetes_ingress_v1" "defillama_answerer" {
  wait_for_load_balancer = true
  metadata {
    name      = "defillama-answerer"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 20
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    ingress_class_name = "nginx"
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
}

resource "kubernetes_secret" "defillama_answerer_config" {
  metadata {
    name      = "defillama-answerer-config"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    "config.yaml" = templatefile("${path.module}/resources/defillama-answerer-config.yaml", {
      prod = local.prod

      postgres_connection_string  = "postgresql://${var.postgres_user}:${var.postgres_password}@postgres.api.svc.cluster.local:5432/defillama-answerer"
      ipfs_gateway_endpoint       = var.answerer_ipfs_gateway_endpoint,
      data_cdn_endpoint           = "https://${var.data_cdn_domain}"
      data_manager_endpoint       = "https://${local.data_manager_domain}",
      data_manager_api_key        = var.answerer_data_manager_api_key,
      defillama_answerer_api_port = local.defillama_answerer_api_port,

      rpc_url_gnosis              = var.rpc_url_gnosis,
      answerer_private_key_gnosis = var.answerer_private_key_gnosis

      rpc_url_sepolia              = var.rpc_url_sepolia,
      answerer_private_key_sepolia = var.answerer_private_key_sepolia

      rpc_url_scroll_sepolia              = var.rpc_url_scroll_sepolia
      answerer_private_key_scroll_sepolia = var.answerer_private_key_scroll_sepolia

      rpc_url_polygon_mumbai              = var.rpc_url_polygon_mumbai
      answerer_private_key_polygon_mumbai = var.answerer_private_key_polygon_mumbai
    })
  }
}
