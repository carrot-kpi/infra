resource "digitalocean_vpc" "k8s" {
  name     = "k8s"
  region   = "nyc1"
  ip_range = "10.128.0.0/16"
}

data "digitalocean_kubernetes_versions" "k8s_version" {
  version_prefix = "1.26."
}

resource "digitalocean_kubernetes_cluster" "main" {
  name         = "api"
  version      = data.digitalocean_kubernetes_versions.k8s_version.latest_version
  region       = "nyc1"
  auto_upgrade = true
  vpc_uuid     = digitalocean_vpc.k8s.id

  node_pool {
    name       = "worker-pool"
    size       = "s-2vcpu-4gb"
    node_count = 2
  }
}

resource "digitalocean_kubernetes_node_pool" "monitoring" {
  cluster_id = digitalocean_kubernetes_cluster.main.id

  name       = "monitoring-pool"
  size       = "s-1vcpu-2gb"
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
