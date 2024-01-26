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
          app               = "pinner"
          indexable_logs    = true
          indexable_metrics = true
        }
      }
      spec {
        container {
          name              = "pinner"
          image             = "luzzif/carrot-kpi-ipfs-pinner:v0.14.0"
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
}

resource "kubernetes_secret" "pinner_config" {
  metadata {
    name      = "pinner-config"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    "config.yaml" = templatefile("${path.module}/resources/pinner-config.yaml", {
      prod                       = local.prod
      postgres_connection_string = "postgresql://${var.postgres_user}:${var.postgres_password}@postgres.api.svc.cluster.local:5432/ipfs-pinner",
      data_manager_endpoint      = "https://${local.data_manager_domain}",
      data_manager_api_key       = var.ipfs_pinner_data_manager_api_key,
      rpc_url_gnosis             = var.rpc_url_gnosis,
      rpc_url_sepolia            = var.rpc_url_sepolia,
      rpc_url_scroll_sepolia     = var.rpc_url_scroll_sepolia
      rpc_url_polygon_mumbai     = var.rpc_url_polygon_mumbai
    })
  }
}
