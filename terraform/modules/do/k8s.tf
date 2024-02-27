data "digitalocean_kubernetes_versions" "k8s_version" {
  version_prefix = "1.28."
}

resource "digitalocean_kubernetes_cluster" "main" {
  name         = "${terraform.workspace}-cluster"
  version      = data.digitalocean_kubernetes_versions.k8s_version.latest_version
  region       = "nyc1"
  auto_upgrade = true

  node_pool {
    name       = "${terraform.workspace}-worker-pool"
    size       = local.prod ? "s-2vcpu-4gb" : "s-1vcpu-2gb"
    node_count = 2
  }
}

resource "digitalocean_kubernetes_node_pool" "monitoring" {
  cluster_id = digitalocean_kubernetes_cluster.main.id

  name       = "${terraform.workspace}-monitoring-pool"
  size       = local.prod ? "s-2vcpu-2gb" : "s-1vcpu-2gb"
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
