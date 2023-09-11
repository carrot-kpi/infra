resource "kubernetes_deployment" "ipfs_pinner" {
  metadata {
    name      = "ipfs-pinner"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector {
      match_labels = {
        app = "pinner"
      }
    }
    template {
      metadata {
        labels = {
          app            = "pinner"
          indexable_logs = true
        }
      }
      spec {
        container {
          name              = "pinner"
          image             = "luzzif/carrot-kpi-ipfs-pinner:v0.7.2"
          image_pull_policy = "IfNotPresent"
          env {
            name  = "CONFIG_PATH"
            value = "/custom/config.yaml"
          }
          volume_mount {
            name       = "pinner-config"
            mount_path = "/custom"
          }
        }
        volume {
          name = "pinner-config"
          secret {
            secret_name = "pinner-config"
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_stateful_set.ipfs_node
  ]
}
