// aws
variable "aws_cloudfront_distribution_domain" {
  description = "The domain name from which static files hosted on S3 buckets will be served by AWS cloudfront."
}
variable "aws_static_carrot_kpi_certificate_dns_records" {
  description = "The records used to validate ownership of the domain name used to serve data from cloudront."
}

// do
variable "do_token" {
  description = "The DigitalOcean API token used to manage resources."
}

// ipfs
variable "ipfs_node_0_peer_id" {
  description = "The peer id of the first IPFS node in the cluster."
}
variable "ipfs_node_1_peer_id" {
  description = "The peer id of the second IPFS node in the cluster."
}

// misc
variable "cluster_ingress_ip" {
  description = "The IP from which the services internal to the Kubernetes cluster can be accessed."
}
variable "base_api_domain" {
  description = "The base domain from which the services internal to the Kubernetes cluster will be exposed through subdomains."
}