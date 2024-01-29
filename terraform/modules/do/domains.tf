locals {
  defillama_answerer_subdomain                = "defillama-answerer"
  prometheus_subdomain                        = "prometheus"
  grafana_subdomain                           = "grafana"
  kubernetes_dashboard_subdomain              = "k8s"
  data_manager_subdomain                      = "data-manager"
  ui_lib_subdomain                            = "ui"
  app_subdomain                               = "app"
  documentation_subdomain                     = "docs"
  alpha_app_subdomain                         = "alpha"
  staging_erc20_kpi_token_template_subdomain  = "erc20-kpi-token-template"
  staging_defillama_oracle_template_subdomain = "defillama-oracle-template"
}

resource "digitalocean_domain" "base" {
  name = var.base_domain
}

// api related stuff

# resource "digitalocean_record" "ipfs_gateway" {
#   domain = digitalocean_domain.base.name
#   type   = "A"
#   name   = local.prod ? "${var.ipfs_gateway_subdomain}.api" : "${var.ipfs_gateway_subdomain}.api.staging"
#   value  = var.cluster_ingress_ip
# }

resource "digitalocean_record" "prometheus" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.prod ? local.prometheus_subdomain : "${local.prometheus_subdomain}.staging"
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "data_manager" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.prod ? "${local.data_manager_subdomain}.api" : "${local.data_manager_subdomain}.api.staging"
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "defillama_answerer" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.prod ? "${local.defillama_answerer_subdomain}.api" : "${local.defillama_answerer_subdomain}.api.staging"
  value  = var.cluster_ingress_ip
}

# resource "digitalocean_record" "ipfs_dnsaddr_0" {
#   domain = digitalocean_domain.base.name
#   type   = "TXT"
#   name   = local.prod ? "_dnsaddr.api.ipfs-0" : "_dnsaddr.api.staging.ipfs-0"
#   value  = "dnsaddr=/ip4/${var.cluster_ingress_ip}/tcp/40000/ws/p2p/${var.ipfs_node_0_peer_id}"
# }

# resource "digitalocean_record" "ipfs_dnsaddr_1" {
#   domain = digitalocean_domain.base.name
#   type   = "TXT"
#   name   = local.prod ? "_dnsaddr.api.ipfs-1" : "_dnsaddr.api.staging.ipfs-1"
#   value  = "dnsaddr=/ip4/${var.cluster_ingress_ip}/tcp/40001/ws/p2p/${var.ipfs_node_1_peer_id}"
# }

// app and frontend related stuff

resource "digitalocean_record" "letsencrypt_caa" {
  domain = digitalocean_domain.base.name
  type   = "CAA"
  name   = "@"
  flags  = 0
  tag    = "issue"
  value  = "letsencrypt.org."
}

resource "digitalocean_record" "amazon_caa" {
  domain = var.base_domain
  type   = "CAA"
  name   = "@"
  flags  = 0
  tag    = "issue"
  value  = "amazon.com."
}

resource "digitalocean_record" "grafana_dashboard" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.prod ? "${local.grafana_subdomain}" : "${local.grafana_subdomain}.staging"
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "kubernetes_dashboard" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.prod ? "${local.kubernetes_dashboard_subdomain}" : "${local.kubernetes_dashboard_subdomain}.staging"
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "landing_page" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.prod ? "@" : "staging"
  value  = "76.76.21.21"
}

resource "digitalocean_record" "certificate_verification" {
  for_each = {
    for dvo in var.data_bucket_cdn_dns_records : dvo.domain_name => {
      type  = dvo.resource_record_type
      name  = dvo.resource_record_name
      value = dvo.resource_record_value
    }
  }

  domain = var.base_domain
  type   = each.value.type
  name   = each.value.name
  value  = each.value.value
  ttl    = 30
}

resource "digitalocean_record" "data_bucket" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.prod ? "data" : "data.staging"
  value  = "${var.data_bucket_cdn_domain}."
}

resource "digitalocean_record" "landing_page_www" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.prod ? "www" : "www.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "ui" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.prod ? local.ui_lib_subdomain : "${local.ui_lib_subdomain}.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "app" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.prod ? local.app_subdomain : "${local.app_subdomain}.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "docs" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.prod ? local.documentation_subdomain : "${local.documentation_subdomain}.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "alpha" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.prod ? local.alpha_app_subdomain : "${local.alpha_app_subdomain}.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "erc20_kpi_token_staging" {
  count = local.prod ? 0 : 1

  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = "${local.staging_erc20_kpi_token_template_subdomain}.staging"
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "defillama_oracle_staging" {
  count = local.prod ? 0 : 1

  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = "${local.staging_defillama_oracle_template_subdomain}.staging"
  value  = "cname.vercel-dns.com."
}

