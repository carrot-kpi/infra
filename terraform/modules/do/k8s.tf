data "digitalocean_kubernetes_versions" "k8s_version" {
  version_prefix = "1.26."
}

resource "digitalocean_kubernetes_cluster" "main" {
  name         = local.prod ? "prod-cluster" : "staging-cluster"
  version      = data.digitalocean_kubernetes_versions.k8s_version.latest_version
  region       = "nyc1"
  auto_upgrade = true

  node_pool {
    name       = local.prod ? "prod-worker-pool" : "staging-worker-pool"
    size       = local.prod ? "s-2vcpu-4gb" : "s-1vcpu-2gb"
    node_count = 2
  }
}

resource "digitalocean_kubernetes_node_pool" "monitoring" {
  cluster_id = digitalocean_kubernetes_cluster.main.id

  name       = local.prod ? "prod-monitoring-pool" : "staging-monitoring-pool"
  size       = local.prod ? "s-1vcpu-2gb" : "s-1vcpu-2gb"
  node_count = 1
  tags       = ["monitoring"]

  labels = {
    services_type = "monitoring"
  }

  taint {
    key    = "monitoring-service"
    value  = "true"
    effect = "NoSchedule"
  }
}
