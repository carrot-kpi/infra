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
          app            = "defillama-answerer"
          indexable_logs = true
        }
      }
      spec {
        container {
          name              = "defillama-answerer"
          image             = "luzzif/carrot-kpi-defillama-answerer:v0.2.3"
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

  depends_on = [
    kubernetes_stateful_set.ipfs_node,
    kubernetes_deployment.ipfs_pinner,
  ]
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
