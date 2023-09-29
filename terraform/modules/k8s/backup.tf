resource "kubernetes_namespace" "backup" {
  count = local.prod ? 1 : 0

  metadata {
    name = "backup"
  }
}


resource "kubernetes_secret" "velero_digitalocean_bucket_credentials" {
  count = local.prod ? 1 : 0

  metadata {
    name      = "velero-digitalocean-bucket-credentials"
    namespace = kubernetes_namespace.backup.0.metadata.0.name
  }

  data = {
    content = templatefile("${path.module}/charts/velero/s3-credentials-template.txt", {
      name       = "default"
      access_id  = var.do_spaces_access_id
      secret_key = var.do_spaces_secret_key
    })
  }
}

resource "helm_release" "velero" {
  count = local.prod ? 1 : 0

  name       = "velero"
  repository = "https://vmware-tanzu.github.io/helm-charts/"
  chart      = "velero"
  namespace  = kubernetes_namespace.backup.0.metadata.0.name

  values = [
    templatefile("${path.module}/charts/velero/values.yaml", {
      digitalocean_bucket_name                    = var.velero_digitalocean_backups_bucket_data.name
      digitalocean_bucket_domain                  = "https://${var.velero_digitalocean_backups_bucket_data.endpoint}"
      digitalocean_bucket_region                  = var.velero_digitalocean_backups_bucket_data.region
      digitalocean_bucket_credentials_secret_name = kubernetes_secret.velero_digitalocean_bucket_credentials.0.metadata.0.name
      digitalocean_bucket_credentials_secret_key  = "content"
    })
  ]
}
