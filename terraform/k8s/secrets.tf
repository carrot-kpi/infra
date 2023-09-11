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
