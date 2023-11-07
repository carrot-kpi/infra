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
          image             = "luzzif/carrot-kpi-ipfs-pinner:v0.13.7"
          image_pull_policy = "IfNotPresent"
          env {
            name  = "CONFIG_PATH"
            value = "/custom/config.yaml"
          }
          env {
            name  = "RUST_LOG"
            value = "trace"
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
      web3_storage_api_key       = var.ipfs_pinner_web3_storage_api_key,
      postgres_connection_string = "postgresql://${var.postgres_user}:${var.postgres_password}@postgres.api.svc.cluster.local:5432/ipfs-pinner",
      rpc_url_gnosis             = var.rpc_url_gnosis,
      rpc_url_sepolia            = var.rpc_url_sepolia,
      rpc_url_scroll_sepolia     = var.rpc_url_scroll_sepolia
      rpc_url_polygon_mumbai     = var.rpc_url_polygon_mumbai
    })
  }
}
