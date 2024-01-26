# locals {
#   cluster_ingress_ip = data.kubernetes_ingress_v1.main.status.0.load_balancer.0.ingress.0.ip

#   ipfs_cluster_replicas_amount = local.prod ? 2 : 1

#   kubo_init_scripts_volume_name         = "kubo-init-scripts"
#   ipfs_cluster_init_scripts_volume_name = "ipfs-cluster-init-scripts"

#   kubo_storage_volume_name         = "kubo-storage"
#   ipfs_cluster_storage_volume_name = "ipfs-cluster-storage"

#   ipfs_gateway_domain = local.prod ? "${var.ipfs_gateway_subdomain}.api.${var.base_domain}" : "${var.ipfs_gateway_subdomain}.api.staging.${var.base_domain}"
# }

# resource "kubernetes_stateful_set" "ipfs_node" {
#   metadata {
#     name      = "ipfs-node"
#     namespace = kubernetes_namespace.api.metadata.0.name
#   }
#   spec {
#     service_name = "ipfs-node"
#     selector {
#       match_labels = {
#         app = "node"
#       }
#     }
#     replicas = local.ipfs_cluster_replicas_amount
#     template {
#       metadata {
#         labels = {
#           app = "node"
#         }
#       }
#       spec {
#         init_container {
#           name    = "init-kubo"
#           image   = "ipfs/kubo:v0.22.0"
#           command = ["sh", "/custom/init-kubo.sh"]
#           volume_mount {
#             name       = local.kubo_init_scripts_volume_name
#             mount_path = "/custom"
#           }
#           volume_mount {
#             name       = local.kubo_storage_volume_name
#             mount_path = "/data/ipfs"
#           }
#         }
#         init_container {
#           name    = "init-identity"
#           image   = "alpine:latest"
#           command = ["sh", "/custom/init-identity.sh"]
#           volume_mount {
#             name       = local.kubo_init_scripts_volume_name
#             mount_path = "/custom"
#           }
#           volume_mount {
#             name       = local.kubo_storage_volume_name
#             mount_path = "/data/ipfs"
#           }
#         }
#         container {
#           name              = "kubo"
#           image             = "ipfs/kubo:v0.22.0"
#           image_pull_policy = "IfNotPresent"
#           env {
#             name  = "IPFS_PATH"
#             value = "/data/ipfs"
#           }
#           port {
#             name           = "kubo-swarm"
#             protocol       = "TCP"
#             container_port = 4001
#           }
#           port {
#             name           = "kubo-api"
#             protocol       = "TCP"
#             container_port = 5001
#           }
#           port {
#             name           = "kubo-gateway"
#             protocol       = "TCP"
#             container_port = 8080
#           }
#           liveness_probe {
#             tcp_socket {
#               port = "kubo-swarm"
#             }
#             initial_delay_seconds = 5
#             timeout_seconds       = 5
#             period_seconds        = 15
#           }
#           volume_mount {
#             name       = local.kubo_storage_volume_name
#             mount_path = "/data/ipfs"
#           }
#         }
#         container {
#           name    = "cluster"
#           image   = "ipfs/ipfs-cluster:1.0.6"
#           command = ["sh", "/custom/init.sh"]
#           env {
#             name = "CLUSTER_RESTAPI_BASICAUTHCREDENTIALS"
#             value_from {
#               secret_key_ref {
#                 name = kubernetes_secret.ipfs_cluster.metadata.0.name
#                 key  = "ipfs_cluster_rest_api_basic_auth_credentials"
#               }
#             }
#           }
#           env {
#             name  = "CLUSTER_MONITOR_PING_INTERVAL"
#             value = "3m"
#           }
#           env {
#             name  = "CLUSTER_IPFSPROXY_LISTENMULTIADDRESS"
#             value = "/ip4/0.0.0.0/tcp/9095"
#           }
#           env {
#             name  = "CLUSTER_RESTAPI_HTTPLISTENMULTIADDRESS"
#             value = "/ip4/0.0.0.0/tcp/9094"
#           }
#           port {
#             name           = "cluster-rest"
#             protocol       = "TCP"
#             container_port = 9094
#           }
#           port {
#             name           = "cluster-proxy"
#             protocol       = "TCP"
#             container_port = 9095
#           }
#           port {
#             name           = "cluster-swarm"
#             protocol       = "TCP"
#             container_port = 9096
#           }
#           liveness_probe {
#             tcp_socket {
#               port = "cluster-swarm"
#             }
#             initial_delay_seconds = 5
#             timeout_seconds       = 5
#             period_seconds        = 10
#           }
#           volume_mount {
#             name       = local.ipfs_cluster_storage_volume_name
#             mount_path = "/data/ipfs-cluster"
#           }
#           volume_mount {
#             name       = local.ipfs_cluster_init_scripts_volume_name
#             mount_path = "/custom"
#           }
#         }
#         volume {
#           name = local.kubo_init_scripts_volume_name
#           secret {
#             secret_name = kubernetes_secret.kubo_init_scripts.metadata.0.name
#           }
#         }
#         volume {
#           name = local.ipfs_cluster_init_scripts_volume_name
#           secret {
#             secret_name = kubernetes_secret.ipfs_cluster_init_scripts.metadata.0.name
#           }
#         }
#       }
#     }
#     volume_claim_template {
#       metadata {
#         name      = local.ipfs_cluster_storage_volume_name
#         namespace = kubernetes_namespace.api.metadata.0.name
#       }
#       spec {
#         storage_class_name = var.persistent_volume_storage_class
#         access_modes       = ["ReadWriteOnce"]
#         resources {
#           requests = {
#             storage = var.ipfs_cluster_storage_volume_size
#           }
#         }
#       }
#     }
#     volume_claim_template {
#       metadata {
#         name      = local.kubo_storage_volume_name
#         namespace = kubernetes_namespace.api.metadata.0.name
#       }
#       spec {
#         storage_class_name = var.persistent_volume_storage_class
#         access_modes       = ["ReadWriteOnce"]
#         resources {
#           requests = {
#             storage = var.ipfs_storage_volume_size
#           }
#         }
#       }
#     }
#   }
# }

# resource "kubernetes_service_v1" "ipfs_cluster" {
#   metadata {
#     name      = "ipfs-node"
#     namespace = kubernetes_namespace.api.metadata.0.name
#   }
#   spec {
#     selector = {
#       app = "node"
#     }
#     port {
#       name        = "kubo-gateway"
#       port        = 8080
#       target_port = "kubo-gateway"
#     }
#     port {
#       name        = "kubo-swarm"
#       protocol    = "TCP"
#       port        = 4001
#       target_port = "kubo-swarm"
#     }
#     port {
#       name        = "cluster-swarm"
#       port        = 9096
#       target_port = "cluster-swarm"
#     }
#     port {
#       name        = "cluster-proxy"
#       port        = 9095
#       target_port = "cluster-proxy"
#     }
#     port {
#       name        = "cluster-rest"
#       port        = 9094
#       target_port = "cluster-rest"
#     }
#   }
# }

# resource "kubernetes_service_v1" "ipfs_node_0_swarm" {
#   metadata {
#     name      = "ipfs-node-0-swarm"
#     namespace = kubernetes_namespace.api.metadata.0.name
#   }
#   spec {
#     selector = {
#       app = "node"
#       "statefulset.kubernetes.io/pod-name" : "ipfs-node-0"
#     }
#     port {
#       name        = "kubo-swarm"
#       port        = 4001
#       protocol    = "TCP"
#       target_port = "kubo-swarm"
#     }
#     port {
#       name        = "cluster-swarm"
#       port        = 9096
#       protocol    = "TCP"
#       target_port = 9096
#     }
#   }
# }

# resource "kubernetes_service_v1" "ipfs_node_1_swarm" {
#   metadata {
#     name      = "ipfs-node-1-swarm"
#     namespace = kubernetes_namespace.api.metadata.0.name
#   }
#   spec {
#     selector = {
#       app = "node"
#       "statefulset.kubernetes.io/pod-name" : "ipfs-node-1"
#     }
#     port {
#       name        = "kubo-swarm"
#       port        = 4001
#       protocol    = "TCP"
#       target_port = "kubo-swarm"
#     }
#   }
# }

# resource "kubernetes_ingress_v1" "ipfs_gateway" {
#   wait_for_load_balancer = true
#   metadata {
#     name      = "ipfs-gateway"
#     namespace = kubernetes_namespace.api.metadata.0.name
#     annotations = {
#       "cert-manager.io/issuer"                            = "letsencrypt"
#       "nginx.ingress.kubernetes.io/limit-rps"             = 50
#       "nginx.ingress.kubernetes.io/limit-req-status-code" = 429
#     }
#   }
#   spec {
#     ingress_class_name = "nginx"
#     tls {
#       hosts       = [local.ipfs_gateway_domain]
#       secret_name = "ipfs-gateway-ingress-tls"
#     }
#     rule {
#       host = local.ipfs_gateway_domain
#       http {
#         path {
#           path      = "/ipfs"
#           path_type = "Prefix"
#           backend {
#             service {
#               name = kubernetes_service_v1.ipfs_cluster.metadata.0.name
#               port {
#                 number = 8080
#               }
#             }
#           }
#         }
#       }
#     }
#   }
# }

# resource "kubernetes_secret" "ipfs_cluster" {
#   metadata {
#     name      = "ipfs-cluster"
#     namespace = kubernetes_namespace.api.metadata.0.name
#   }

#   data = {
#     ipfs_cluster_rest_api_basic_auth_credentials = var.ipfs_cluster_rest_api_basic_auth_credentials
#   }
# }

# resource "kubernetes_secret" "kubo_init_scripts" {
#   metadata {
#     name      = "kubo-init-scripts"
#     namespace = kubernetes_namespace.api.metadata.0.name
#   }

#   data = {
#     "init-kubo.sh" = templatefile("${path.module}/scripts/init-kubo.sh", {
#       storage_volume_size = var.ipfs_storage_volume_size
#       node_0_multiaddr    = "/ip4/${local.cluster_ingress_ip}/tcp/40000/ws"
#       node_1_multiaddr    = "/ip4/${local.cluster_ingress_ip}/tcp/40001/ws"
#     })
#     "init-identity.sh" = templatefile("${path.module}/scripts/init-identity.sh", {
#       ipfs_node_0_peer_id          = var.ipfs_node_0_peer_id
#       ipfs_node_0_peer_private_key = var.ipfs_node_0_peer_private_key

#       ipfs_node_1_peer_id          = var.ipfs_node_1_peer_id
#       ipfs_node_1_peer_private_key = var.ipfs_node_1_peer_private_key
#     })
#   }
# }

# resource "kubernetes_secret" "ipfs_cluster_init_scripts" {
#   metadata {
#     name      = "ipfs-cluster-init-scripts"
#     namespace = kubernetes_namespace.api.metadata.0.name
#   }

#   data = {
#     "init.sh" = templatefile("${path.module}/scripts/init-cluster.sh", {
#       secret                     = var.ipfs_cluster_secret
#       bootstrap_peer_id          = var.ipfs_cluster_bootstrap_peer_id
#       bootstrap_peer_private_key = var.ipfs_cluster_bootstrap_peer_private_key
#     })
#   }
# }
