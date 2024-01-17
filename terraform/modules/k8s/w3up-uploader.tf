resource "kubernetes_deployment" "w3up_uploader" {
  metadata {
    name      = "w3up-uploader"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector {
      match_labels = {
        app = "w3up-uploader"
      }
    }
    template {
      metadata {
        labels = {
          app               = "w3up-uploader"
          indexable_logs    = true
          indexable_metrics = true
        }
      }
      spec {
        container {
          name              = "w3up-uploader"
          image             = "luzzif/carrot-kpi-w3up-uploader:v0.2.1"
          image_pull_policy = "IfNotPresent"
          env {
            name  = "HOST"
            value = "0.0.0.0"
          }
          env {
            name  = "PORT"
            value = 3333
          }
          env {
            name = "W3UP_PRINCIPAL_KEY"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.w3up_uploader.metadata.0.name
                key  = "w3up_principal_key"
              }
            }
          }
          env {
            name = "W3UP_DELEGATION_PROOF"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.w3up_uploader.metadata.0.name
                key  = "w3up_delegation_proof"
              }
            }
          }
          port {
            name           = "api"
            protocol       = "TCP"
            container_port = 3333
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
}

resource "kubernetes_service_v1" "w3up_uploader" {
  metadata {
    name      = "w3up-uploader"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector = {
      app = "w3up-uploader"
    }
    port {
      name        = "api"
      port        = 3333
      protocol    = "TCP"
      target_port = "api"
    }
  }
}

resource "kubernetes_secret" "w3up_uploader" {
  metadata {
    name      = "w3up-uploader"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    w3up_principal_key    = var.w3up_principal_key
    w3up_delegation_proof = var.w3up_delegation_proof
  }
}
