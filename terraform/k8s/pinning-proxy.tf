resource "kubernetes_deployment" "pinning_proxy" {
  metadata {
    name      = "pinning-proxy"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector {
      match_labels = {
        app = "pinning-proxy"
      }
    }
    template {
      metadata {
        labels = {
          app            = "pinning-proxy"
          indexable_logs = true
        }
      }
      spec {
        container {
          name              = "pinning-proxy"
          image             = "luzzif/carrot-kpi-pinning-proxy:v0.6.1"
          image_pull_policy = "IfNotPresent"
          env {
            name  = "HOST"
            value = "0.0.0.0"
          }
          env {
            name  = "PORT"
            value = 2222
          }
          env {
            name = "JWT_SECRET"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.pinning_proxy.metadata.0.name
                key  = "jwt_secret"
              }
            }
          }
          env {
            name = "DB_CONNECTION_STRING"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.pinning_proxy.metadata.0.name
                key  = "postgres_connection_string"
              }
            }
          }
          env {
            name  = "IPFS_CLUSTER_BASE_URL"
            value = "http://ipfs-node:9094"
          }
          env {
            name = "IPFS_CLUSTER_AUTH_USER"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.ipfs_node.metadata.0.name
                key  = "cluster_rest_api_user"
              }
            }
          }
          env {
            name = "IPFS_CLUSTER_AUTH_PASSWORD"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.ipfs_node.metadata.0.name
                key  = "cluster_rest_api_password"
              }
            }
          }
          port {
            name           = "api"
            protocol       = "TCP"
            container_port = 2222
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
      }
    }
  }

  depends_on = [
    kubernetes_stateful_set.ipfs_node,
    kubernetes_deployment.ipfs_pinner,
  ]
}

resource "kubernetes_service_v1" "pinning_proxy" {
  metadata {
    name      = "pinning-proxy"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector = {
      app = "pinning-proxy"
    }
    port {
      name        = "api"
      port        = 2222
      protocol    = "TCP"
      target_port = "api"
    }
  }
}
