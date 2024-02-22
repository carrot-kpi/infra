output "defillama_answerer_domain" {
  description = "The subdomain from which the DefiLlama answerer is exposed."
  value       = join(".", [local.defillama_answerer_subdomain, var.base_domain])
}

output "grafana_domain" {
  description = "The subdomain from which Grafana is exposed."
  value       = join(".", [local.grafana_dashboard_subdomain, var.base_domain])
}

output "kubernetes_dashboard_domain" {
  description = "The subdomain from which the Kubernetes dashboard is exposed."
  value       = join(".", [local.k8s_dashboard_subdomain, var.base_domain])
}

output "data_manager_domain" {
  description = "The subdomain from which the data manager service is exposed."
  value       = join(".", [local.data_manager_subdomain, var.base_domain])
}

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

output "log_chunks_bucket_data" {
  description = "Generic data regarding the created log chunks bucket."
  value = {
    name     = digitalocean_spaces_bucket.log_chunks.name
    region   = digitalocean_spaces_bucket.log_chunks.region
    endpoint = digitalocean_spaces_bucket.log_chunks.endpoint
  }
}

output "logs_ruler_bucket_data" {
  description = "Generic data regarding the created logs ruler bucket."
  value = {
    name     = digitalocean_spaces_bucket.logs_ruler.name
    region   = digitalocean_spaces_bucket.logs_ruler.region
    endpoint = digitalocean_spaces_bucket.logs_ruler.endpoint
  }
}

output "logs_admin_bucket_data" {
  description = "Generic data regarding the created logs admin bucket."
  value = {
    name     = digitalocean_spaces_bucket.logs_admin.name
    region   = digitalocean_spaces_bucket.logs_admin.region
    endpoint = digitalocean_spaces_bucket.logs_admin.endpoint
  }
}

