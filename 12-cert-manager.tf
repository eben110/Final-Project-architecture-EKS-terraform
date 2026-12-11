# cert-manager: issues and renews TLS certificates (e.g. from Let's Encrypt)
resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = var.cert_manager_chart_version
  namespace        = "cert-manager"
  create_namespace = true

  # ADDED: Forces Terraform to wait until cert-manager pods are healthy
  wait    = true
  atomic  = true
  timeout = 600

  values = [yamlencode({
    crds = {
      enabled = true
    }
  })]

  depends_on = [aws_eks_node_group.node_group]
}

# Let's Encrypt ClusterIssuer, installed from the local chart in
# charts/cluster-issuer
resource "helm_release" "cluster_issuer" {
  name      = "cluster-issuer"
  chart     = "${path.module}/charts/cluster-issuer"
  namespace = helm_release.cert_manager.namespace

  # ADDED: Same here, wait for the issuer to be ready
  wait    = true
  atomic  = true
  timeout = 300

  values = [yamlencode(merge(
    {
      name             = var.cluster_issuer_name
      server           = var.letsencrypt_server
      ingressClassName = var.ingress_class_name
    },
    var.letsencrypt_email == "" ? {} : { email = var.letsencrypt_email },
  ))]

  depends_on = [helm_release.cert_manager]
}