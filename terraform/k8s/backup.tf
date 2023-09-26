resource "kubernetes_namespace" "backup" {
  metadata {
    name = "backup"
  }
}

resource "kubectl_manifest" "kubo_storage_snapshot" {
  count = var.local ? 0 : local.ipfs_cluster_replicas_amount

  yaml_body = templatefile("${path.module}/resources/volume-snapshot.yaml", {
    namespace   = kubernetes_namespace.backup.metadata.0.name
    volume_name = "${local.kubo_storage_volume_name}-${kubernetes_stateful_set.ipfs_node.metadata.0.name}-${count.index}"
  })
}

resource "kubectl_manifest" "ipfs_cluster_storage_snapshot" {
  count = var.local ? 0 : local.ipfs_cluster_replicas_amount

  yaml_body = templatefile("${path.module}/resources/volume-snapshot.yaml", {
    namespace   = kubernetes_namespace.backup.metadata.0.name
    volume_name = "${local.ipfs_cluster_storage_volume_name}-${kubernetes_stateful_set.ipfs_node.metadata.0.name}-${count.index}"
  })
}

resource "kubectl_manifest" "postgres_storage_snapshot" {
  count = var.local ? 0 : local.postgres_replicas_amount

  yaml_body = templatefile("${path.module}/resources/volume-snapshot.yaml", {
    namespace   = kubernetes_namespace.backup.metadata.0.name
    volume_name = "${local.postgres_storage_volume_name}-${kubernetes_stateful_set.postgres.metadata.0.name}-${count.index}"
  })
}

resource "kubectl_manifest" "grafana_storage_snapshot" {
  count = var.local ? 0 : 1

  yaml_body = templatefile("${path.module}/resources/volume-snapshot.yaml", {
    namespace   = kubernetes_namespace.backup.metadata.0.name
    volume_name = local.grafana_storage_volume_name
  })
}

resource "kubectl_manifest" "loki_storage_snapshot" {
  count = var.local ? 0 : 1

  yaml_body = templatefile("${path.module}/resources/volume-snapshot.yaml", {
    namespace   = kubernetes_namespace.backup.metadata.0.name
    volume_name = local.loki_storage_volume_name
  })
}
