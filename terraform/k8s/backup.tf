resource "kubernetes_namespace" "backup" {
  metadata {
    name = "backup"
  }
}

resource "kubernetes_secret" "velero_env" {
  metadata {
    name      = "velero-env"
    namespace = kubernetes_namespace.backup.metadata.0.name
  }

  data = {
    DIGITALOCEAN_TOKEN = var.do_token
  }
}

resource "kubernetes_secret" "velero_digitalocean_bucket_credentials" {
  metadata {
    name      = "velero-digitalocean-bucket-credentials"
    namespace = kubernetes_namespace.backup.metadata.0.name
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
  name       = "velero"
  repository = "https://vmware-tanzu.github.io/helm-charts/"
  chart      = "velero"
  namespace  = kubernetes_namespace.backup.metadata.0.name

  values = [
    templatefile("${path.module}/charts/velero/values.yaml", {
      digitalocean_bucket_name                    = var.velero_digitalocean_backups_bucket.name
      digitalocean_bucket_domain                  = "https://${var.velero_digitalocean_backups_bucket.endpoint}"
      digitalocean_bucket_region                  = var.velero_digitalocean_backups_bucket.region
      digitalocean_bucket_credentials_secret_name = kubernetes_secret.velero_digitalocean_bucket_credentials.metadata.0.name
      digitalocean_bucket_credentials_secret_key  = "content"
      env_secret_name                             = kubernetes_secret.velero_env.metadata.0.name
    })
  ]

  depends_on = [kubernetes_namespace.backup]
}
