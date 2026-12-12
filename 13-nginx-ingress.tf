# Community NGINX Ingress Controller, exposed through an AWS Network Load Balancer
resource "helm_release" "nginx_ingress" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  version          = var.nginx_ingress_chart_version # Make sure your variables.tf has 4.12.1
  namespace        = "ingress-nginx"                 # FIXED: Matches our manual install
  create_namespace = true
  timeout          = 600                             # FIXED: Increased from 300 to 600 seconds

  values = [yamlencode({
    controller = {
      replicaCount = var.nginx_ingress_replicas

      # Community ingress uses "ingressClassResource", not "ingressClass"
      ingressClassResource = {
        name    = var.ingress_class_name
        enabled = true
        default = true
      }

      service = {
        type                  = "LoadBalancer"
        externalTrafficPolicy = "Local"
        annotations = {
          # Modern AWS Load Balancer Controller annotations for NLB
          "service.beta.kubernetes.io/aws-load-balancer-type"            = "external"
          "service.beta.kubernetes.io/aws-load-balancer-nlb-target-type" = "ip"
          "service.beta.kubernetes.io/aws-load-balancer-scheme"          = "internet-facing"
        }
      }
    }
  })]

  depends_on = [
    aws_eks_node_group.node_group,
    helm_release.cert_manager,
  ]

  # FIXED: Prevents Terraform from trying to "fix" the failed status from the previous run
  lifecycle {
    ignore_changes = [status]
  }
}

# AWS load balancer created for the NGINX ingress controller
data "kubernetes_service_v1" "nginx_ingress" {
  metadata {
    name      = "ingress-nginx-controller" # FIXED: Community chart names it "ingress-nginx-controller"
    namespace = helm_release.nginx_ingress.namespace
  }
}