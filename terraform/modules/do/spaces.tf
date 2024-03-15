locals {
  tf_state_bucket_name      = "carrot-tf-state"
  backups_bucket_name       = "prod-carrot-backups"
  log_chunks_bucket_name    = "${terraform.workspace}-carrot-log-chunks"
  logs_ruler_bucket_name    = "${terraform.workspace}-carrot-logs-ruler"
  logs_admin_bucket_name    = "${terraform.workspace}-carrot-logs-admin"
}

resource "digitalocean_spaces_bucket" "tf_state" {
  name = local.tf_state_bucket_name
  acl  = "private"

  lifecycle {
    prevent_destroy = true
  }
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
