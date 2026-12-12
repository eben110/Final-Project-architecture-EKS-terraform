# Security Group for EKS Worker Nodes
resource "aws_security_group" "worker_nodes" {
  name        = "${var.cluster_name}-worker-nodes"
  description = "Security group for EKS worker nodes"
  vpc_id      = aws_vpc.vpc.id

  tags = {
    Name = "${var.cluster_name}-worker-nodes"
  }
}

# --- Ingress: Node-to-Node (Required for CNI / pod-to-pod traffic) ---
resource "aws_vpc_security_group_ingress_rule" "node_to_node" {
  security_group_id            = aws_security_group.worker_nodes.id
  referenced_security_group_id = aws_security_group.worker_nodes.id
  ip_protocol                  = "-1" # All traffic
  description                  = "Allow nodes to communicate with each other"
}

# --- Ingress: From EKS Control Plane (API server -> kubelet + webhooks) ---
# Note: EKS automatically creates the rule for ports 1025-65535. 
# We removed the manual Terraform rule here to prevent the "Duplicate" error.

# --- Ingress: From NLB (Ingress Controller health checks + traffic) ---
# The NLB is created by the NGINX ingress controller. Its SG is created at runtime.
# We allow inbound from the VPC CIDR on 80/443 so the NLB can reach the ingress controller.
# In a stricter environment, create a dedicated SG for the NLB and reference it here.
resource "aws_vpc_security_group_ingress_rule" "from_vpc_https" {
  security_group_id = aws_security_group.worker_nodes.id
  cidr_ipv4         = var.vpc_cidr
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  description       = "Allow HTTPS from within VPC"
}

resource "aws_vpc_security_group_ingress_rule" "from_vpc_http" {
  security_group_id = aws_security_group.worker_nodes.id
  cidr_ipv4         = var.vpc_cidr
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  description       = "Allow HTTP from within VPC"
}

# --- SSH: REMOVED ---
# Do not open port 22 to 0.0.0.0/0 or even to a single IP.
# Use AWS Systems Manager Session Manager for node access instead:
#   aws ssm start-session --target <instance-id>
# See 08-keypair.tf remediation (INF-013) — the key pair is being deleted.

# --- Grafana port 3000: REMOVED ---
# Grafana is exposed via NGINX Ingress with TLS + basic auth.
# It must never be reachable directly via the node IP.

# --- Egress: Allow all outbound (nodes need ECR, S3, STS, etc.) ---
resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.worker_nodes.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Allow all outbound traffic"
}