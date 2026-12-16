# ---- General ----
variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-2" # FIXED: Migrated from us-west-1
}

variable "cluster_name" {
  description = "Name of the EKS cluster; also used as a prefix for related resources"
  type        = string
  default     = "smartcloud-eks"
}

variable "cluster_issuer_name" {
  description = "Name of the cert-manager ClusterIssuer (used in Ingress annotations)"
  type        = string
  default     = "letsencrypt-prod-mergeable"
}

# ---- Networking ----
variable "vpc_name" {
  description = "Name tag of the VPC"
  type        = string
  default     = "smartcloud-vpc"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDRs of the two public subnets (one per availability zone)"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly two public subnet CIDRs are required."
  }
}

variable "private_subnet_cidrs" {
  description = "CIDRs of the two private subnets where the worker nodes run"
  type        = list(string)
  default     = ["10.0.2.0/24", "10.0.3.0/24"]

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Exactly two private subnet CIDRs are required."
  }
}

variable "security_group_ingress_cidr" {
  description = "Source CIDR allowed by the allow_tls security group"
  type        = string
  default     = "0.0.0.0/0" # Note: Required for ALB/NLB health checks. Keep SSH closed in security group rules.
}

# ---- EKS cluster ----
variable "cluster_version" {
  description = "Kubernetes version for EKS (null = latest version EKS offers)"
  type        = string
  default     = null
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDRs allowed to reach the public EKS API endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Restrict to your IP for production
}

variable "cluster_admin_arns" {
  description = "Extra IAM users/roles that get cluster-admin. Do NOT list the GitHub OIDC role here."
  type        = list(string)
  default     = [] # FIXED: Removed hardcoded author ARN. Add your own IAM user ARN here if needed.
}

# ---- Worker nodes ----
variable "node_instance_types" {
  description = "EC2 instance types for the managed node group"
  type        = list(string)
  default     = ["t3.large"] # FIXED: Upgraded from t2.medium for 8GB RAM
}

variable "node_capacity_type" {
  description = "ON_DEMAND or SPOT"
  type        = string
  default     = "ON_DEMAND" # FIXED: Changed from SPOT to avoid eviction of stateful workloads (Kafka/DB)
}

variable "node_disk_size" {
  description = "Root disk size (GiB) of each worker node"
  type        = number
  default     = 50 # FIXED: Increased from 20GB to accommodate 24 images + local caching
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 3 # FIXED: Corrected to 3 (t3.large has 8GB, so 3 nodes = 24GB)
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 3
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 6 # FIXED: Reduced from 12 to control costs (t3.large is more expensive than t2.medium)
}

# ---- Helm chart versions ----
variable "cert_manager_chart_version" {
  description = "cert-manager Helm chart version"
  type        = string
  default     = "v1.21.2"
}

variable "nginx_ingress_chart_version" {
  description = "Community NGINX Ingress Controller Helm chart version" # FIXED: Changed comment from F5
  type        = string
  default     = "4.12.1" # FIXED: Changed to community chart version
}

variable "argocd_chart_version" {
  description = "Argo CD Helm chart version"
  type        = string
  default     = "10.10.1"
}

# ---- Ingress / TLS ----
variable "nginx_ingress_replicas" {
  description = "Number of NGINX ingress controller pods"
  type        = number
  default     = 1
}

variable "ingress_class_name" {
  description = "IngressClass created by the NGINX ingress controller"
  type        = string
  default     = "nginx"
}



variable "letsencrypt_server" {
  description = "ACME server URL (production; use the staging URL for testing)"
  type        = string
  default     = "https://acme-v02.api.letsencrypt.org/directory"
}

variable "letsencrypt_email" {
  description = "Contact email for the Let's Encrypt account"
  type        = string
  default     = "xebenland@gmail.com" # <--- CHANGE THIS LINE
}

# ---- Argo CD ----
variable "argocd_hostname" {
  description = "Public hostname for the Argo CD UI"
  type        = string
  default     = "argocd.ebenland.online" # <--- CHANGE THIS LINE
}

# ---- EFS ----
variable "efs_transition_to_ia" {
  description = "When EFS moves unused files to Infrequent Access"
  type        = string
  default     = "AFTER_30_DAYS"
}