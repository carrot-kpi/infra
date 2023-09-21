resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

resource "helm_release" "promtail" {
  name       = "promtail"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "promtail"
  namespace  = kubernetes_namespace.monitoring.metadata.0.name

  values = [
    file("${path.module}/charts/promtail.yaml")
  ]
}

resource "helm_release" "loki" {
  name       = "loki"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "loki"
  namespace  = kubernetes_namespace.monitoring.metadata.0.name

  values = [
    templatefile("${path.module}/charts/loki.yaml", {
      loki_retention_period    = var.loki_retention_period
      loki_storage_volume_size = var.loki_storage_volume_size
    })
  ]
}

resource "helm_release" "metrics_server" {
  name       = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server"
  chart      = "metrics-server"
  namespace  = kubernetes_namespace.monitoring.metadata.0.name

  values = [
    file("${path.module}/charts/metrics-server.yaml")
  ]
}

resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "prometheus"
  namespace  = kubernetes_namespace.monitoring.metadata.0.name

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
      monitoring_namespace                     = kubernetes_namespace.monitoring.metadata.0.name
      grafana_storage_volume_size              = var.grafana_storage_volume_size
      grafana_telegram_contact_point_chat_id   = var.grafana_telegram_contact_point_chat_id
      grafana_telegram_contact_point_bot_token = var.grafana_telegram_contact_point_bot_token
    })
  ]
}

resource "kubernetes_ingress_v1" "grafana_dashboard" {
  wait_for_load_balancer = true
  metadata {
    name      = "grafana-dashboard"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "kubernetes.io/ingress.class"                       = "nginx"
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 50
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    tls {
      hosts       = [local.grafana_dashboard_domain]
      secret_name = "grafana-dashboard-ingress-tls"
    }
    rule {
      host = local.grafana_dashboard_domain
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = helm_release.grafana.name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.nginx_ingress,
    helm_release.cert_manager,
    helm_release.grafana,
    kubectl_manifest.letsencrypt_issuer
  ]
}
