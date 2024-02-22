locals {
  // apis
  data_manager_subdomain       = join(".", ["data-manager", "api", terraform.workspace])
  defillama_answerer_subdomain = join(".", ["defillama-answerer", "api", terraform.workspace])
  data_bucket_subdomain        = join(".", ["data", terraform.workspace])

  // frontends
  grafana_dashboard_subdomain         = join(".", ["grafana", terraform.workspace])
  k8s_dashboard_subdomain             = join(".", ["k8s", terraform.workspace])
  landing_page_subdomain              = local.prod ? "@" : terraform.workspace
  landing_page_www_subdomain          = local.prod ? "www" : join(".", ["www", terraform.workspace])
  ui_lib_subdomain                    = join(".", ["ui", terraform.workspace])
  app_subdomain                       = join(".", ["app", terraform.workspace])
  documentation_subdomain             = join(".", ["docs", terraform.workspace])
  erc20_kpi_token_template_subdomain  = local.prod ? "" : join(".", ["erc20-kpi-token-template", terraform.workspace])
  defillama_oracle_template_subdomain = local.prod ? "" : join(".", ["defillama-oracle-template", terraform.workspace])
}

resource "digitalocean_domain" "base" {
  name = var.base_domain
}

// allow certificate authorities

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

// apis

resource "digitalocean_record" "data_manager" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.data_manager_subdomain
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "defillama_answerer" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.defillama_answerer_subdomain
  value  = var.cluster_ingress_ip
}

// frontends

resource "digitalocean_record" "grafana_dashboard" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.grafana_dashboard_subdomain
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "k8s_dashboard" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.k8s_dashboard_subdomain
  value  = var.cluster_ingress_ip
}

resource "digitalocean_record" "landing_page" {
  domain = digitalocean_domain.base.name
  type   = "A"
  name   = local.landing_page_subdomain
  value  = "76.76.21.21"
}

resource "digitalocean_record" "data_bucket" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.data_bucket_subdomain
  value  = "${var.data_bucket_cdn_domain}."
}

resource "digitalocean_record" "landing_page_www" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.landing_page_www_subdomain
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "ui" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.ui_lib_subdomain
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "app" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.app_subdomain
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "docs" {
  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.documentation_subdomain
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "erc20_kpi_token_staging" {
  count = local.prod ? 0 : 1

  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.erc20_kpi_token_template_subdomain
  value  = "cname.vercel-dns.com."
}

resource "digitalocean_record" "defillama_oracle_staging" {
  count = local.prod ? 0 : 1

  domain = digitalocean_domain.base.name
  type   = "CNAME"
  name   = local.defillama_oracle_template_subdomain
  value  = "cname.vercel-dns.com."
}

