resource "helm_release" "promtail" {
  name       = "promtail"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "promtail"
  namespace  = kubernetes_namespace.api.metadata.0.name

  values = [
    file("${path.module}/charts/promtail.yaml")
  ]
}

resource "helm_release" "loki" {
  name       = "loki"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "loki"
  namespace  = kubernetes_namespace.api.metadata.0.name

  values = [
    templatefile("${path.module}/charts/loki.yaml", {
      loki_retention_period    = var.loki_retention_period
      loki_storage_volume_size = var.loki_storage_volume_size
    })
  ]
}

resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "prometheus"
  namespace  = kubernetes_namespace.api.metadata.0.name

  values = [
    templatefile("${path.module}/charts/prometheus.yaml", {
      prometheus_retention_period    = var.prometheus_retention_period
      prometheus_storage_volume_size = var.prometheus_storage_volume_size
    })
  ]
}

resource "helm_release" "grafana" {
  name              = "grafana"
  repository        = "https://grafana.github.io/helm-charts"
  chart             = "grafana"
  namespace         = kubernetes_namespace.api.metadata.0.name
  dependency_update = true

  values = [
    templatefile("${path.module}/charts/grafana/grafana.yaml", {
      grafana_storage_volume_size = var.grafana_storage_volume_size
    })
  ]
}
