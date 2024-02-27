// spaces
variable "log_retention_days" {
  type        = number
  description = "The maximum amount of days for which application logs are retained before being deleted from the logs bucket."
}

// domains
variable "data_bucket_cdn_dns_records" {
  description = "The DNS records to add to the base domain so that AWS can verify it and issue a certificate for it."
}
variable "data_bucket_cdn_domain" {
  description = "The domain name for the CDN that will serve the data bucket content."
}
variable "base_domain" {
  type        = string
  description = "The base domain from which the user facing services will be accessible on the internet through subdomains."
}

// k8s
variable "cluster_ingress_ip" {
  type        = string
  description = "The IP from which the services internal to the Kubernetes cluster can be accessed."
}
