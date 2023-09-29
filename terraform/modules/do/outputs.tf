output "k8s_cluster_credentials" {
  description = "The credentials that can be used to connect to the created Kubernetes cluster."
  sensitive   = true
  value = {
    endpoint    = digitalocean_kubernetes_cluster.main.endpoint
    token       = digitalocean_kubernetes_cluster.main.kube_config.0.token
    certificate = base64decode(digitalocean_kubernetes_cluster.main.kube_config.0.cluster_ca_certificate)
  }
}

output "backups_bucket_data" {
  description = "Generic data regarding the created backups bucket. Will be null in case no backups bucket has been created."
  value = length(digitalocean_spaces_bucket.backups) == 1 ? {
    name     = digitalocean_spaces_bucket.backups.0.name
    region   = digitalocean_spaces_bucket.backups.0.region
    endpoint = digitalocean_spaces_bucket.backups.0.endpoint
  } : null
}
