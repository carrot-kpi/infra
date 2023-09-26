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
