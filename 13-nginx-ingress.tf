# Community NGINX Ingress Controller, exposed through an AWS load balancer.
#
# NOTE: the three "aws-load-balancer-*" annotations were removed on purpose.
# They told Kubernetes that the AWS Load Balancer Controller would build the
# load balancer, but that controller is not installed in this project, so the
# Service never received an address and the Helm install timed out.
# With plain type = "LoadBalancer", Kubernetes asks AWS for the load balancer
# itself. This is what worked in the manual install.
resource "helm_release" "nginx_ingress" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  version          = var.nginx_ingress_chart_version
  namespace        = "ingress-nginx"
  create_namespace = true
  timeout          = 600

  values = [yamlencode({
    controller = {
      replicaCount = var.nginx_ingress_replicas
      config = {
        "strict-validate-path-type" = "false"
      }

      ingressClassResource = {
        name    = var.ingress_class_name
        enabled = true
        default = true
      }

      service = {
        type = "LoadBalancer"
      }
    }
  })]

  depends_on = [
    aws_eks_node_group.node_group,
    helm_release.cert_manager,
  ]
}

# AWS load balancer created for the NGINX ingress controller.
# The community chart names the Service "<release name>-controller".
data "kubernetes_service_v1" "nginx_ingress" {
  metadata {
    name      = "ingress-nginx-controller"
    namespace = helm_release.nginx_ingress.namespace
  }
}
