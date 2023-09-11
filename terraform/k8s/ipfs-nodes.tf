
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
