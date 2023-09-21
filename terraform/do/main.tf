terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = ">= 2.4.0"
    }
  }
}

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
    size       = "s-1vcpu-2gb"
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

resource "digitalocean_domain" "main" {
  name = var.base_api_domain
}

resource "digitalocean_record" "vercel_caa" {
  domain = digitalocean_domain.main.name
  type   = "CAA"
  name   = "@"
  flags  = 0
  tag    = "issue"
  value  = "letsencrypt.org."
}

resource "digitalocean_record" "ipfs_gateway" {
  domain = digitalocean_domain.main.name
  type   = "A"
  name   = "gateway"
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "pinning_proxy" {
  domain = digitalocean_domain.main.name
  type   = "A"
  name   = "pinning-proxy"
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "grafana_dashboard" {
  domain = digitalocean_domain.main.name
  type   = "A"
  name   = "grafana-dashboard"
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "defillama_answerer" {
  domain = digitalocean_domain.main.name
  type   = "A"
  name   = "defillama-answerer"
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "static" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "static"
  value  = "${var.aws_cloudfront_distribution_domain}."
}

resource "digitalocean_record" "landing_page" {
  domain = digitalocean_domain.main.name
  type   = "A"
  name   = "@"
  value  = "76.76.21.21"
}

resource "digitalocean_record" "landing_page_www" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "www"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "ui" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "ui"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "app" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "app"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "docs" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "docs"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "teaser" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "teaser"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "alpha" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "alpha"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "erc20_kpi_token_staging" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "erc20-kpi-token-template.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "reality_eth_v3_oracle_staging" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "reality-eth-v3-oracle-template.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "defillama_oracle_staging" {
  domain = digitalocean_domain.main.name
  type   = "CNAME"
  name   = "defillama-oracle-template.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "certificate_verification" {
  for_each = {
    for dvo in var.aws_static_carrot_kpi_certificate_dns_records : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  domain = digitalocean_domain.main.name
  type   = each.value.type
  name   = each.value.name
  value  = each.value.record
}

resource "digitalocean_record" "ipfs_dnsaddr_0" {
  domain = digitalocean_domain.main.name
  type   = "TXT"
  name   = "_dnsaddr.ipfs-0"
  value  = "dnsaddr=/ip4/${var.cluster_ingress_ip}/tcp/40000/ws/p2p/12D3KooWPy8d5w4sMx2Jt6xZzGr5RN8oAHoGovUNUNKax4c2HhBt"
}

resource "digitalocean_record" "ipfs_dnsaddr_1" {
  domain = digitalocean_domain.main.name
  type   = "TXT"
  name   = "_dnsaddr.ipfs-1"
  value  = "dnsaddr=/ip4/${var.cluster_ingress_ip}/tcp/40001/ws/p2p/12D3KooWMvyh55eTC7TGJUxboLsm3dnEhdZbfjs7K2Td3ivBt9ze"
}
