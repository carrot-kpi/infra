locals {
  tf_state_bucket_name      = "carrot-tf-state"
  backups_bucket_name       = "prod-carrot-backups"
  log_chunks_bucket_name    = local.prod ? "prod-carrot-log-chunks" : "staging-carrot-log-chunks"
  logs_ruler_bucket_name    = local.prod ? "prod-carrot-logs-ruler" : "staging-carrot-logs-ruler"
  logs_admin_bucket_name    = local.prod ? "prod-carrot-logs-admin" : "staging-carrot-logs-admin"
  ipfs_data_bucket_name     = local.prod ? "prod-carrot-ipfs-data" : "staging-carrot-ipfs-data"
  ipfs_data_cdn_domain      = local.prod ? "ipfs.${var.base_domain}" : "ipfs.staging.${var.base_domain}"
  static_assets_bucket_name = local.prod ? "prod-carrot-static-assets" : "staging-carrot-static-assets"
  static_assets_cdn_domain  = local.prod ? "static.${var.base_domain}" : "static.staging.${var.base_domain}"

  featured_blacklisted_tokens_name = "featured-blacklisted-kpi-tokens.json"
  featured_blacklisted_tokens_path = "${path.module}/resources/${local.featured_blacklisted_tokens_name}"

  hero_video_webm_name = "hero-video.webm"
  hero_video_webm_path = "${path.module}/resources/${local.hero_video_webm_name}"

  hero_video_mp4_name = "hero-video.mp4"
  hero_video_mp4_path = "${path.module}/resources/${local.hero_video_mp4_name}"

  token_list_name = "token-list.json"
  token_list_path = "${path.module}/resources/${local.token_list_name}"

  token_list_logo_name = "token-list-logo.png"
  token_list_logo_path = "${path.module}/resources/${local.token_list_logo_name}"
}

resource "digitalocean_spaces_bucket" "tf_state" {
  name = local.tf_state_bucket_name
  acl  = "private"
}

resource "digitalocean_spaces_bucket" "backups" {
  count = local.prod ? 1 : 0

  name = local.backups_bucket_name
  acl  = "private"
}

resource "digitalocean_spaces_bucket" "log_chunks" {
  name = local.log_chunks_bucket_name
  lifecycle_rule {
    enabled = true
    expiration {
      days = var.log_retention_days
    }
  }
  acl = "private"
}

resource "digitalocean_spaces_bucket" "logs_ruler" {
  name = local.logs_ruler_bucket_name
  acl  = "private"
}

resource "digitalocean_spaces_bucket" "logs_admin" {
  name = local.logs_admin_bucket_name
  acl  = "private"
}

resource "digitalocean_spaces_bucket" "static_assets" {
  name   = local.static_assets_bucket_name
  region = "nyc3"
  acl    = "public-read"
}

resource "digitalocean_spaces_bucket_cors_configuration" "static_assets" {
  bucket = digitalocean_spaces_bucket.static_assets.name
  region = "nyc3"

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET"]
    allowed_origins = ["*"]
    max_age_seconds = 3000
  }
}

resource "digitalocean_certificate" "static_assets" {
  name    = local.prod ? "prod-static-assets-cdn" : "staging-static-assets-cdn"
  type    = "lets_encrypt"
  domains = [local.static_assets_cdn_domain]
}

resource "digitalocean_cdn" "static_assets" {
  origin           = digitalocean_spaces_bucket.static_assets.bucket_domain_name
  custom_domain    = local.static_assets_cdn_domain
  certificate_name = digitalocean_certificate.static_assets.name
}

resource "digitalocean_spaces_bucket_object" "featured_blacklisted_tokens" {
  acl          = "public-read"
  bucket       = digitalocean_spaces_bucket.static_assets.name
  region       = "nyc3"
  key          = local.featured_blacklisted_tokens_name
  source       = local.featured_blacklisted_tokens_path
  content_type = "application/json"
  etag         = filemd5(local.featured_blacklisted_tokens_path)
}

resource "digitalocean_spaces_bucket_object" "hero_video_webm" {
  acl          = "public-read"
  bucket       = digitalocean_spaces_bucket.static_assets.name
  region       = "nyc3"
  key          = local.hero_video_webm_name
  source       = local.hero_video_webm_path
  content_type = "video/webm"
  etag         = filemd5(local.hero_video_webm_path)
}

resource "digitalocean_spaces_bucket_object" "hero_video_mp4" {
  acl          = "public-read"
  bucket       = digitalocean_spaces_bucket.static_assets.name
  region       = "nyc3"
  key          = local.hero_video_mp4_name
  source       = local.hero_video_mp4_path
  content_type = "video/mp4"
  etag         = filemd5(local.hero_video_mp4_path)
}

resource "digitalocean_spaces_bucket_object" "token_list" {
  acl          = "public-read"
  bucket       = digitalocean_spaces_bucket.static_assets.name
  region       = "nyc3"
  key          = local.token_list_name
  source       = local.token_list_path
  content_type = "application/json"
  etag         = filemd5(local.token_list_path)
}

resource "digitalocean_spaces_bucket_object" "token_list_logo" {
  acl          = "public-read"
  bucket       = digitalocean_spaces_bucket.static_assets.name
  region       = "nyc3"
  key          = local.token_list_logo_name
  source       = local.token_list_logo_path
  content_type = "image/png"
  etag         = filemd5(local.token_list_logo_path)
}

resource "digitalocean_spaces_bucket" "ipfs_data" {
  name   = local.ipfs_data_bucket_name
  region = "nyc3"
  acl    = "public-read"
}

resource "digitalocean_spaces_bucket_cors_configuration" "ipfs_data" {
  bucket = digitalocean_spaces_bucket.ipfs_data.name
  region = "nyc3"

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET"]
    allowed_origins = ["*"]
    max_age_seconds = 3000
  }
}

resource "digitalocean_certificate" "ipfs_data" {
  name    = local.prod ? "prod-ipfs-data-cdn" : "staging-ipfs-data-cdn"
  type    = "lets_encrypt"
  domains = [local.ipfs_data_cdn_domain]
}

resource "digitalocean_cdn" "ipfs_data" {
  origin           = digitalocean_spaces_bucket.ipfs_data.bucket_domain_name
  custom_domain    = local.ipfs_data_cdn_domain
  certificate_name = digitalocean_certificate.ipfs_data.name
}
