resource "kubernetes_namespace" "nginx" {
  metadata {
    name = "nginx"
  }
}

resource "helm_release" "nginx_ingress" {
  name       = "nginx-ingress"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  namespace  = kubernetes_namespace.nginx.metadata.0.name

  values = [
    templatefile("${path.module}/charts/nginx-ingress-values.yaml", {
      do_loadbalancer_name = "${terraform.workspace}-k8s-ingress"
    })
  ]
}


resource "helm_release" "cert_manager" {
  count = var.local ? 0 : 1

  name       = "cert-manager"
  repository = "https://charts.jetstack.io"
  chart      = "cert-manager"
  namespace  = kubernetes_namespace.nginx.metadata.0.name

  set {
    name  = "installCRDs"
    value = "true"
  }
}

resource "kubernetes_manifest" "letsencrypt_issuer_monitoring" {
  count = var.local ? 0 : 1

  manifest = yamldecode(templatefile("${path.module}/resources/cert-issuer.yaml", {
    namespace = kubernetes_namespace.monitoring.metadata.0.name
  }))
}

resource "kubernetes_manifest" "letsencrypt_issuer_api" {
  count = var.local ? 0 : 1

  manifest = yamldecode(templatefile("${path.module}/resources/cert-issuer.yaml", {
    namespace = kubernetes_namespace.api.metadata.0.name
  }))
}
