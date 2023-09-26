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

resource "digitalocean_record" "ipfs_dnsaddr_0" {
  domain = digitalocean_domain.main.name
  type   = "TXT"
  name   = "_dnsaddr.ipfs-0"
  value  = "dnsaddr=/ip4/${var.cluster_ingress_ip}/tcp/40000/ws/p2p/${var.ipfs_node_0_peer_id}"
}

resource "digitalocean_record" "ipfs_dnsaddr_1" {
  domain = digitalocean_domain.main.name
  type   = "TXT"
  name   = "_dnsaddr.ipfs-1"
  value  = "dnsaddr=/ip4/${var.cluster_ingress_ip}/tcp/40001/ws/p2p/${var.ipfs_node_1_peer_id}"
}
