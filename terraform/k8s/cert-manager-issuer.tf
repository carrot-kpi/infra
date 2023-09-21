resource "helm_release" "cert_manager" {
  count = var.local ? 0 : 1

  name       = "cert-manager"
  repository = "https://charts.jetstack.io"
  chart      = "cert-manager"
  namespace  = "cert-manager"
  create_namespace = true

  set {
    name  = "installCRDs"
    value = "true"
  }
}

resource "kubectl_manifest" "letsencrypt_issuer" {
  count = var.local ? 0 : 1

  yaml_body = templatefile("${path.module}/resources/cert-issuer.yaml", {
    namespace = kubernetes_namespace.api.metadata.0.name
  })

  depends_on = [
    helm_release.cert_manager
  ]
}
