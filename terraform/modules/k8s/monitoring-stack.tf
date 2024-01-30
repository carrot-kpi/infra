locals {
  grafana_dashboard_domain    = local.prod ? "${var.grafana_subdomain}.${var.base_domain}" : "${var.grafana_subdomain}.staging.${var.base_domain}"
  kubernetes_dashboard_domain = local.prod ? "${var.kubernetes_dashboard_subdomain}.${var.base_domain}" : "${var.kubernetes_dashboard_subdomain}.staging.${var.base_domain}"
  grafana_storage_volume_name = "grafana"
  loki_storage_volume_name    = "storage-loki"
}

resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

resource "helm_release" "kubernetes_dashboard" {
  name       = "kubernetes-dashboard"
  repository = "https://kubernetes.github.io/dashboard"
  chart      = "kubernetes-dashboard"
  namespace  = kubernetes_namespace.monitoring.metadata.0.name

  values = [
    file("${path.module}/charts/kubernetes-dashboard.yaml")
  ]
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
      storage_volume_size = var.loki_storage_volume_size

      storage_type = terraform.workspace == "local" ? "filesystem" : "s3"

      chunks_bucket_name = var.loki_digitalocean_log_chunks_bucket_data.name
      ruler_bucket_name  = var.loki_digitalocean_logs_ruler_bucket_data.name
      admin_bucket_name  = var.loki_digitalocean_logs_admin_bucket_data.name

      digitalocean_bucket_endpoint          = "https://${var.loki_digitalocean_log_chunks_bucket_data.endpoint}"
      digitalocean_bucket_region            = var.loki_digitalocean_log_chunks_bucket_data.region
      digitalocean_bucket_access_key_id     = var.do_spaces_access_id
      digitalocean_bucket_secret_access_key = var.do_spaces_secret_key
    })
  ]
}

resource "helm_release" "prometheus" {
  name              = "prometheus"
  repository        = "https://prometheus-community.github.io/helm-charts"
  chart             = "prometheus"
  version           = "25.10.0"
  namespace         = kubernetes_namespace.monitoring.metadata.0.name
  dependency_update = true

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
  namespace         = kubernetes_namespace.monitoring.metadata.0.name
  dependency_update = true

  values = [
    templatefile("${path.module}/charts/grafana/grafana.yaml", {
      monitoring_namespace                     = kubernetes_namespace.monitoring.metadata.0.name
      grafana_storage_volume_name              = local.grafana_storage_volume_name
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
    namespace = kubernetes_namespace.monitoring.metadata.0.name
    annotations = {
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 50
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    ingress_class_name = "nginx"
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
}

resource "kubernetes_ingress_v1" "kubernetes_dashboard" {
  wait_for_load_balancer = true
  metadata {
    name      = "kubernetes-dashboard"
    namespace = kubernetes_namespace.monitoring.metadata.0.name
    annotations = {
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 50
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
      "nginx.ingress.kubernetes.io/backend-protocol"      = "HTTPS"
    }
  }
  spec {
    ingress_class_name = "nginx"
    tls {
      hosts       = [local.kubernetes_dashboard_domain]
      secret_name = "kubernetes-dashboard-ingress-tls"
    }
    rule {
      host = local.kubernetes_dashboard_domain
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = helm_release.kubernetes_dashboard.name
              port {
                number = 443
              }
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_secret_v1" "kubernetes_admin_user_secret" {
  metadata {
    name      = "admin-token"
    namespace = kubernetes_namespace.monitoring.metadata.0.name
    annotations = {
      "kubernetes.io/service-account.name" = "admin"
    }
  }

  type = "kubernetes.io/service-account-token"
}

resource "kubernetes_service_account" "kubernetes_admin_user" {
  metadata {
    name      = "admin"
    namespace = kubernetes_namespace.monitoring.metadata.0.name
  }
}

resource "kubernetes_cluster_role_binding" "kubernetes_admin_user" {
  metadata {
    name = "admin"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin"
  }

  subject {
    kind      = "ServiceAccount"
    name      = "admin"
    namespace = kubernetes_namespace.monitoring.metadata.0.name
  }
}
