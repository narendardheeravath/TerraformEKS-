# ---------------------------------------------------------------------------
# General
# ---------------------------------------------------------------------------
aws_region   = "us-east-1"
project_name = "myapp"
environment  = "dev"

# ---------------------------------------------------------------------------
# Network
# ---------------------------------------------------------------------------
vpc_cidr = "10.0.0.0/16"
az_count = 3

# ---------------------------------------------------------------------------
# EKS Cluster
# ---------------------------------------------------------------------------
kubernetes_version                   = "1.29"
cluster_endpoint_public_access       = true
cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"] # Restrict to your IP in production

cloudwatch_log_retention_days = 30
cluster_log_types             = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

# ---------------------------------------------------------------------------
# Access Entries — add IAM role/user ARNs to grant cluster-admin
# ---------------------------------------------------------------------------
# admin_role_arns = ["arn:aws:iam::123456789012:role/MyDevRole"]
admin_role_arns = []

# ---------------------------------------------------------------------------
# Node Groups  (defaults are fine for dev — override for production)
# ---------------------------------------------------------------------------
node_groups = {
  general = {
    min_size       = 1
    max_size       = 5
    desired_size   = 2
    instance_types = ["t3.medium"]
    capacity_type  = "ON_DEMAND"
    disk_size      = 50
    labels         = { role = "general" }
    taints         = []
  }
  spot = {
    min_size       = 0
    max_size       = 10
    desired_size   = 1
    instance_types = ["t3.medium", "t3.large", "t3a.medium"]
    capacity_type  = "SPOT"
    disk_size      = 50
    labels         = { role = "spot" }
    taints = [{
      key    = "spot"
      value  = "true"
      effect = "NO_SCHEDULE"
    }]
  }
}

# ---------------------------------------------------------------------------
# EKS Add-ons
# ---------------------------------------------------------------------------
enable_cluster_addons  = true
coredns_version        = "" # e.g. "v1.11.1-eksbuild.9"
kube_proxy_version     = "" # e.g. "v1.29.3-eksbuild.2"
vpc_cni_version        = "" # e.g. "v1.18.1-eksbuild.3"
ebs_csi_driver_version = "" # e.g. "v1.30.0-eksbuild.1"
