terraform {
  required_providers {
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = ">= 1.14.0"
    }
  }
}

resource "kubernetes_namespace" "api" {
  metadata {
    name = "api"
  }
}

resource "kubernetes_secret" "pinning_proxy" {
  metadata {
    name      = "pinning-proxy"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    jwt_secret                 = var.pinning_proxy_jwt_secret
    postgres_connection_string = "postgresql://${var.postgres_user}:${var.postgres_password}@postgres.api.svc.cluster.local:5432/pinning-proxy"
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

resource "kubernetes_secret" "ipfs_node" {
  metadata {
    name      = "ipfs-node"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    bootstrap_peer_private_key              = var.bootstrap_peer_private_key
    cluster_secret                          = var.cluster_secret
    cluster_rest_api_user                   = var.cluster_rest_api_user
    cluster_rest_api_password               = var.cluster_rest_api_password
    cluster_rest_api_basic_auth_credentials = "${var.cluster_rest_api_user}:${var.cluster_rest_api_password}"
  }
}

data "kubernetes_ingress_v1" "pinning_proxy" {
  metadata {
    name      = kubernetes_ingress_v1.pinning_proxy.metadata.0.name
    namespace = kubernetes_namespace.api.metadata.0.name
  }
}

data "kubernetes_service_v1" "ipfs_node_0_swarm" {
  metadata {
    name      = kubernetes_service_v1.ipfs_node_0_swarm.metadata.0.name
    namespace = kubernetes_namespace.api.metadata.0.name
  }
}

data "kubernetes_service_v1" "ipfs_node_1_swarm" {
  metadata {
    name      = kubernetes_service_v1.ipfs_node_1_swarm.metadata.0.name
    namespace = kubernetes_namespace.api.metadata.0.name
  }
}

resource "kubernetes_config_map" "ipfs_init_scripts" {
  metadata {
    name      = "ipfs-init-scripts"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    "init-kubo.sh" = templatefile("${path.module}/scripts/init-kubo.sh", {
      node_0_ip = data.kubernetes_service_v1.ipfs_node_0_swarm.status.0.load_balancer.0.ingress.0.ip
      node_1_ip = data.kubernetes_service_v1.ipfs_node_1_swarm.status.0.load_balancer.0.ingress.0.ip
    })
    "init-cluster.sh" = file("${path.module}/scripts/init-cluster.sh")
  }
}

resource "kubernetes_secret" "pinner_config" {
  metadata {
    name      = "pinner-config"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    "config.yaml" = templatefile("${path.module}/resources/pinner-config.yaml", {
      web3_storage_api_key      = var.web3_storage_api_key,
      ws_rpc_url_gnosis         = var.ws_rpc_url_gnosis,
      ws_rpc_url_sepolia        = var.ws_rpc_url_sepolia,
      ws_rpc_url_scroll_sepolia = var.ws_rpc_url_scroll_sepolia
    })
  }
}

locals {
  defillama_answerer_api_port = 2223
}

resource "kubernetes_secret" "defillama_answerer_config" {
  metadata {
    name      = "defillama-answerer-config"
    namespace = kubernetes_namespace.api.metadata.0.name
  }

  data = {
    "config.yaml" = templatefile("${path.module}/resources/defillama-answerer-config.yaml", {
      postgres_connection_string  = "postgresql://${var.postgres_user}:${var.postgres_password}@postgres.api.svc.cluster.local:5432/defillama-answerer"
      web3_storage_api_key        = var.web3_storage_api_key,
      defillama_answerer_api_port = local.defillama_answerer_api_port,

      ws_rpc_url_gnosis           = var.ws_rpc_url_gnosis,
      answerer_private_key_gnosis = var.answerer_private_key_gnosis

      ws_rpc_url_sepolia           = var.ws_rpc_url_sepolia,
      answerer_private_key_sepolia = var.answerer_private_key_sepolia

      ws_rpc_url_scroll_sepolia           = var.ws_rpc_url_scroll_sepolia
      answerer_private_key_scroll_sepolia = var.answerer_private_key_scroll_sepolia
    })
  }
}

resource "kubernetes_stateful_set" "ipfs_node" {
  metadata {
    name      = "ipfs-node"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    service_name = "ipfs-node"
    selector {
      match_labels = {
        app = "node"
      }
    }
    replicas = 2
    template {
      metadata {
        labels = {
          app = "node"
        }
      }
      spec {
        init_container {
          name    = "init-kubo"
          image   = "ipfs/kubo:latest"
          command = ["sh", "/custom/init-kubo.sh"]
          volume_mount {
            name       = "init-scripts"
            mount_path = "/custom"
          }
          volume_mount {
            name       = "ipfs-storage"
            mount_path = "/data/ipfs"
          }
        }
        container {
          name              = "kubo"
          image             = "ipfs/kubo:latest"
          image_pull_policy = "IfNotPresent"
          port {
            name           = "kubo-swarm-tcp"
            protocol       = "TCP"
            container_port = 4001
          }
          port {
            name           = "kubo-swarm-udp"
            protocol       = "UDP"
            container_port = 4001
          }
          port {
            name           = "kubo-api"
            protocol       = "TCP"
            container_port = 5001
          }
          port {
            name           = "kubo-gateway"
            protocol       = "TCP"
            container_port = 8080
          }
          liveness_probe {
            tcp_socket {
              port = "kubo-swarm-tcp"
            }
            initial_delay_seconds = 5
            timeout_seconds       = 5
            period_seconds        = 15
          }
          volume_mount {
            name       = "ipfs-storage"
            mount_path = "/data/ipfs"
          }
          volume_mount {
            name       = "init-scripts"
            mount_path = "/custom"
          }
        }
        container {
          name    = "cluster"
          image   = "ipfs/ipfs-cluster:latest"
          command = ["sh", "/custom/init-cluster.sh"]
          env {
            name  = "SERVICE_NAME"
            value = kubernetes_service_v1.ipfs_node.metadata.0.name
          }
          env {
            name = "BOOTSTRAP_PEER_PRIVATE_KEY"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.ipfs_node.metadata.0.name
                key  = "bootstrap_peer_private_key"
              }
            }
          }
          env {
            name = "CLUSTER_SECRET"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.ipfs_node.metadata.0.name
                key  = "cluster_secret"
              }
            }
          }
          env {
            name = "CLUSTER_RESTAPI_BASICAUTHCREDENTIALS"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.ipfs_node.metadata.0.name
                key  = "cluster_rest_api_basic_auth_credentials"
              }
            }
          }
          env {
            name  = "CLUSTER_MONITOR_PING_INTERVAL"
            value = "3m"
          }
          env {
            name  = "CLUSTER_IPFSPROXY_LISTENMULTIADDRESS"
            value = "/ip4/0.0.0.0/tcp/9095"
          }
          env {
            name  = "CLUSTER_RESTAPI_HTTPLISTENMULTIADDRESS"
            value = "/ip4/0.0.0.0/tcp/9094"
          }
          env {
            name  = "BOOTSTRAP_PEER_ID"
            value = var.bootstrap_peer_id
          }
          port {
            name           = "cluster-rest"
            protocol       = "TCP"
            container_port = 9094
          }
          port {
            name           = "cluster-proxy"
            protocol       = "TCP"
            container_port = 9095
          }
          port {
            name           = "cluster-swarm"
            protocol       = "TCP"
            container_port = 9096
          }
          liveness_probe {
            tcp_socket {
              port = "cluster-swarm"
            }
            initial_delay_seconds = 5
            timeout_seconds       = 5
            period_seconds        = 10
          }
          volume_mount {
            name       = "cluster-storage"
            mount_path = "/data/ipfs-cluster"
          }
          volume_mount {
            name       = "init-scripts"
            mount_path = "/custom"
          }
        }
        volume {
          name = "init-scripts"
          config_map {
            name = "ipfs-init-scripts"
          }
        }
      }
    }
    volume_claim_template {
      metadata {
        name      = "cluster-storage"
        namespace = kubernetes_namespace.api.metadata.0.name
      }
      spec {
        storage_class_name = var.persistent_volume_storage_class
        access_modes       = ["ReadWriteOnce"]
        resources {
          requests = {
            storage = var.cluster_storage_volume_size
          }
        }
      }
    }
    volume_claim_template {
      metadata {
        name      = "ipfs-storage"
        namespace = kubernetes_namespace.api.metadata.0.name
      }
      spec {
        storage_class_name = var.persistent_volume_storage_class
        access_modes       = ["ReadWriteOnce"]
        resources {
          requests = {
            storage = var.ipfs_storage_volume_size
          }
        }
      }
    }
  }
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
    replicas = 1
    template {
      metadata {
        labels = {
          app = "postgres"
        }
      }
      spec {
        container {
          name  = "postgres"
          image = "postgres:latest"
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
            name       = "storage"
            mount_path = "/var/lib/postgresql/data"
          }
        }
      }
    }
    volume_claim_template {
      metadata {
        name      = "storage"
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

resource "kubernetes_deployment" "pinning_proxy" {
  metadata {
    name      = "pinning-proxy"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector {
      match_labels = {
        app = "pinning-proxy"
      }
    }
    template {
      metadata {
        labels = {
          app            = "pinning-proxy"
          indexable_logs = true
        }
      }
      spec {
        container {
          name              = "pinning-proxy"
          image             = "luzzif/carrot-kpi-pinning-proxy:v0.6.1"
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
                name = kubernetes_secret.pinning_proxy.metadata.0.name
                key  = "jwt_secret"
              }
            }
          }
          env {
            name = "DB_CONNECTION_STRING"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.pinning_proxy.metadata.0.name
                key  = "postgres_connection_string"
              }
            }
          }
          env {
            name  = "IPFS_CLUSTER_BASE_URL"
            value = "http://ipfs-node:9094"
          }
          env {
            name = "IPFS_CLUSTER_AUTH_USER"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.ipfs_node.metadata.0.name
                key  = "cluster_rest_api_user"
              }
            }
          }
          env {
            name = "IPFS_CLUSTER_AUTH_PASSWORD"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.ipfs_node.metadata.0.name
                key  = "cluster_rest_api_password"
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

  depends_on = [
    kubernetes_stateful_set.ipfs_node,
    kubernetes_deployment.ipfs_pinner,
  ]
}

resource "kubernetes_deployment" "defillama_answerer" {
  metadata {
    name      = "defillama-answerer"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector {
      match_labels = {
        app = "defillama-answerer"
      }
    }
    template {
      metadata {
        labels = {
          app            = "defillama-answerer"
          indexable_logs = true
        }
      }
      spec {
        container {
          name              = "defillama-answerer"
          image             = "luzzif/carrot-kpi-defillama-answerer:v0.2.3"
          image_pull_policy = "IfNotPresent"
          env {
            name  = "CONFIG_PATH"
            value = "/custom/config.yaml"
          }
          volume_mount {
            name       = "defillama-answerer-config"
            mount_path = "/custom"
          }
          port {
            name           = "api"
            protocol       = "TCP"
            container_port = local.defillama_answerer_api_port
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
        volume {
          name = "defillama-answerer-config"
          secret {
            secret_name = "defillama-answerer-config"
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_stateful_set.ipfs_node,
    kubernetes_deployment.ipfs_pinner,
  ]
}

resource "helm_release" "metrics_server" {
  name             = "metrics-server"
  repository       = "https://kubernetes-sigs.github.io/metrics-server/"
  chart            = "metrics-server"
  namespace        = "metrics-server"

  values = [
    templatefile("${path.module}/charts/metrics-server.yaml", {
      kubelet_insecure_tls_arg = var.local ? "--kubelet-insecure-tls" : ""
    })
  ]
}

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

resource "helm_release" "grafana" {
  name              = "grafana"
  repository        = "https://grafana.github.io/helm-charts"
  chart             = "grafana"
  namespace         = kubernetes_namespace.api.metadata.0.name
  dependency_update = true
  version           = "6.59.0"

  values = [
    templatefile("${path.module}/charts/grafana/grafana.yaml", {
      grafana_storage_volume_size = var.grafana_storage_volume_size
    })
  ]
}

resource "helm_release" "nginx_ingress" {
  name       = "nginx-ingress"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  namespace  = kubernetes_namespace.api.metadata.0.name

  values = [
    file("${path.module}/charts/nginx-ingress-values.yaml")
  ]
}

resource "helm_release" "cert_manager" {
  count = var.local ? 0 : 1

  name       = "cert-manager"
  repository = "https://charts.jetstack.io"
  chart      = "cert-manager"
  namespace  = "cert-manager"

  set {
    name  = "installCRDs"
    value = "true"
  }
}

resource "kubectl_manifest" "letsencrypt_issuer" {
  count = var.local ? 0 : 1

  yaml_body = templatefile("${path.module}/resources/cert-issuer.yaml", {
    namespace = kubernetes_namespace.api.metadata.0.name
  })

  depends_on = [
    helm_release.cert_manager
  ]
}

resource "kubernetes_service_v1" "ipfs_node" {
  metadata {
    name      = "ipfs-node"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector = {
      app = "node"
    }
    port {
      name        = "kubo-gateway"
      port        = 8080
      target_port = "kubo-gateway"
    }
    port {
      name        = "kubo-swarm-udp"
      protocol    = "UDP"
      port        = 4001
      target_port = "kubo-swarm-udp"
    }
    port {
      name        = "kubo-swarm-tcp"
      protocol    = "TCP"
      port        = 4001
      target_port = "kubo-swarm-tcp"
    }
    port {
      name        = "cluster-swarm"
      port        = 9096
      target_port = "cluster-swarm"
    }
    port {
      name        = "cluster-proxy"
      port        = 9095
      target_port = "cluster-proxy"
    }
    port {
      name        = "cluster-rest"
      port        = 9094
      target_port = "cluster-rest"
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

resource "kubernetes_service_v1" "ipfs_node_0_swarm" {
  metadata {
    name      = "ipfs-node-0-swarm"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "service.beta.kubernetes.io/do-loadbalancer-name" : "ipfs-node-0"
    }
  }
  spec {
    type = "LoadBalancer"
    selector = {
      app = "node"
      "statefulset.kubernetes.io/pod-name" : "ipfs-node-0"
    }
    port {
      name        = "kubo-swarm-udp"
      port        = 4001
      protocol    = "UDP"
      target_port = "kubo-swarm-udp"
    }
    port {
      name        = "kubo-swarm-tcp"
      port        = 4001
      protocol    = "TCP"
      target_port = "kubo-swarm-tcp"
    }
  }
}

resource "kubernetes_service_v1" "ipfs_node_1_swarm" {
  metadata {
    name      = "ipfs-node-1-swarm"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "service.beta.kubernetes.io/do-loadbalancer-name" : "ipfs-node-1"
    }
  }
  spec {
    type = "LoadBalancer"
    selector = {
      app = "node"
      "statefulset.kubernetes.io/pod-name" : "ipfs-node-1"
    }
    port {
      name        = "kubo-swarm-udp"
      port        = 4001
      protocol    = "UDP"
      target_port = "kubo-swarm-udp"
    }
    port {
      name        = "kubo-swarm-tcp"
      port        = 4001
      protocol    = "TCP"
      target_port = "kubo-swarm-tcp"
    }
  }
}

resource "kubernetes_service_v1" "pinning_proxy" {
  metadata {
    name      = "pinning-proxy"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector = {
      app = "pinning-proxy"
    }
    port {
      name        = "api"
      port        = 2222
      protocol    = "TCP"
      target_port = "api"
    }
  }
}

resource "kubernetes_service_v1" "defillama_answerer" {
  metadata {
    name      = "defillama-answerer"
    namespace = kubernetes_namespace.api.metadata.0.name
  }
  spec {
    selector = {
      app = "defillama-answerer"
    }
    port {
      name        = "api"
      port        = local.defillama_answerer_api_port
      protocol    = "TCP"
      target_port = "api"
    }
  }
}

locals {
  ipfs_gateway_domain       = "gateway.${var.base_api_domain}"
  pinning_proxy_domain      = "pinning-proxy.${var.base_api_domain}"
  grafana_dashboard_domain  = "grafana-dashboard.${var.base_api_domain}"
  defillama_answerer_domain = "defillama-answerer.${var.base_api_domain}"
}

resource "kubernetes_ingress_v1" "ipfs_gateway" {
  wait_for_load_balancer = true
  metadata {
    name      = "ipfs-gateway"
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
      hosts       = [local.ipfs_gateway_domain]
      secret_name = "ipfs-gateway-ingress-tls"
    }
    rule {
      host = local.ipfs_gateway_domain
      http {
        path {
          path      = "/ipfs"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.ipfs_node.metadata.0.name
              port {
                number = 8080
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
    kubectl_manifest.letsencrypt_issuer
  ]
}

resource "kubernetes_ingress_v1" "pinning_proxy" {
  wait_for_load_balancer = true
  metadata {
    name      = "pinning-proxy"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "kubernetes.io/ingress.class"                       = "nginx"
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 20
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    tls {
      hosts       = [local.pinning_proxy_domain]
      secret_name = "pinning-proxy-ingress-tls"
    }
    rule {
      host = local.pinning_proxy_domain
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.pinning_proxy.metadata.0.name
              port {
                number = 2222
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
    kubectl_manifest.letsencrypt_issuer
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

resource "kubernetes_ingress_v1" "defillama_answerer" {
  wait_for_load_balancer = true
  metadata {
    name      = "defillama-answerer"
    namespace = kubernetes_namespace.api.metadata.0.name
    annotations = {
      "kubernetes.io/ingress.class"                       = "nginx"
      "cert-manager.io/issuer"                            = "letsencrypt"
      "nginx.ingress.kubernetes.io/limit-rps"             = 20
      "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
    }
  }
  spec {
    tls {
      hosts       = [local.defillama_answerer_domain]
      secret_name = "defillama-answerer-ingress-tls"
    }
    rule {
      host = local.defillama_answerer_domain
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.defillama_answerer.metadata.0.name
              port {
                number = local.defillama_answerer_api_port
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
    kubectl_manifest.letsencrypt_issuer
  ]
}
