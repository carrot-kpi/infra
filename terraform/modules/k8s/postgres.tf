locals {
  postgres_replicas_amount     = 1
  postgres_storage_volume_name = "postgres-storage"
}

resource "kubernetes_stateful_set" "postgres" {
  metadata {
    name      = "postgres"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    service_name = "postgres"
    selector {
      match_labels = {
        app = "postgres"
      }
    }
    replicas = local.postgres_replicas_amount
    template {
      metadata {
        labels = {
          app            = "postgres"
          indexable_logs = true
        }
      }
      spec {
        container {
          name  = "postgres"
          image = "postgres:16-alpine"
          env {
            name = "POSTGRES_USER"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.postgres.metadata.0.name
                key  = "user"
              }
            }
          }
          env {
            name = "POSTGRES_PASSWORD"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.postgres.metadata.0.name
                key  = "password"
              }
            }
          }
          env {
            name  = "PGDATA"
            value = "/var/lib/postgresql/data/pgdata"
          }
          port {
            name           = "postgres"
            protocol       = "TCP"
            container_port = 5432
          }
          liveness_probe {
            tcp_socket {
              port = "postgres"
            }
            initial_delay_seconds = 5
            timeout_seconds       = 5
            period_seconds        = 10
          }
          volume_mount {
            name       = local.postgres_storage_volume_name
            mount_path = "/var/lib/postgresql/data"
          }
        }
      }
    }
    volume_claim_template {
      metadata {
        name      = local.postgres_storage_volume_name
        namespace = kubernetes_namespace.api.metadata.0.name
      }
      spec {
        storage_class_name = var.persistent_volume_storage_class
        access_modes       = ["ReadWriteOnce"]
        resources {
          requests = {
            storage = var.postgres_storage_volume_size
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "postgres" {
  metadata {
    name      = "postgres"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector = {
      app = "postgres"
    }
    port {
      name        = "postgres"
      port        = 5432
      target_port = "postgres"
    }
  }
}

resource "kubernetes_secret" "postgres" {
  metadata {
    name      = "postgres"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    user     = var.postgres_user
    password = var.postgres_password
  }
}
