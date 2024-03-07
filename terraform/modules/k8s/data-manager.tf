resource "kubernetes_deployment" "data_manager" {
  metadata {
    name      = "data-manager"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector {
      match_labels = {
        app = "data-manager"
      }
    }
    template {
      metadata {
        labels = {
          app               = "data-manager"
          indexable_logs    = true
          indexable_metrics = true
        }
      }
      spec {
        container {
          name              = "data-manager"
          image             = "luzzif/carrot-kpi-data-manager:v0.4.1"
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
                name = kubernetes_secret.data_manager.metadata.0.name
                key  = "jwt_secret"
              }
            }
          }
          env {
            name = "DB_CONNECTION_STRING"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.data_manager.metadata.0.name
                key  = "postgres_connection_string"
              }
            }
          }
          env {
            name  = "DISABLE_IPFS_PERSISTENCE"
            value = terraform.workspace == "dev"
          }
          env {
            name = "W3UP_PRINCIPAL_KEY"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.data_manager.metadata.0.name
                key  = "w3up_principal_key"
              }
            }
          }
          env {
            name = "W3UP_DELEGATION_PROOF"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.data_manager.metadata.0.name
                key  = "w3up_delegation_proof"
              }
            }
          }
          env {
            name  = "S3_BUCKET"
            value = var.data_manager_data_bucket_data.name
          }
          env {
            name = "S3_ACCESS_KEY_ID"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.data_manager.metadata.0.name
                key  = "s3_access_key_id"
              }
            }
          }
          env {
            name = "S3_SECRET_ACCESS_KEY"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.data_manager.metadata.0.name
                key  = "s3_secret_access_key"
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
}

resource "kubernetes_service_v1" "data_manager" {
  metadata {
    name      = "data-manager"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector = {
      app = "data-manager"
    }
    port {
      name        = "api"
      port        = 2222
      protocol    = "TCP"
      target_port = "api"
    }
  }
}

resource "kubernetes_ingress_v1" "data_manager" {
  wait_for_load_balancer = true
  metadata {
    name      = "data-manager"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 20
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
      "nginx.ingress.kubernetes.io/proxy-body-size"       = "5m"
    }
  }
  spec {
    ingress_class_name = "nginx"
    tls {
      hosts       = [var.data_manager_domain]
      secret_name = "data-manager-ingress-tls"
    }
    rule {
      host = var.data_manager_domain
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.data_manager.metadata.0.name
              port {
                number = 2222
              }
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_secret" "data_manager" {
  metadata {
    name      = "data-manager"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    jwt_secret                 = var.data_manager_jwt_secret
    postgres_connection_string = "postgresql://${var.postgres_user}:${var.postgres_password}@postgres.api.svc.cluster.local:5432/data-manager",
    w3up_principal_key         = var.data_manager_w3up_principal_key
    w3up_delegation_proof      = var.data_manager_w3up_delegation_proof
    s3_access_key_id           = var.data_manager_iam_access_key
    s3_secret_access_key       = var.data_manager_iam_secret_access_key
  }
}
