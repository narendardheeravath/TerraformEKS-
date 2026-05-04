# ---------------------------------------------------------------------------
# General
# ---------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region where the EKS cluster will be created."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name — used as a prefix for all resource names."
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Deployment environment. Must be one of: dev, staging, prod."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

# ---------------------------------------------------------------------------
# VPC
# ---------------------------------------------------------------------------

variable "vpc_cidr" {
  description = "CIDR block for the VPC (e.g. 10.0.0.0/16)."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones to use (2 or 3)."
  type        = number
  default     = 3

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

# ---------------------------------------------------------------------------
# EKS Cluster
# ---------------------------------------------------------------------------

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.29"
}

variable "cluster_endpoint_public_access" {
  description = "Whether the EKS API server endpoint is publicly accessible."
  type        = bool
  default     = true
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDRs allowed to reach the public EKS API endpoint. Restrict in production."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "cluster_log_types" {
  description = "EKS control-plane log types to enable."
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "cloudwatch_log_retention_days" {
  description = "Retention period (days) for EKS control-plane CloudWatch logs."
  type        = number
  default     = 30
}

# ---------------------------------------------------------------------------
# IAM / Access
# ---------------------------------------------------------------------------

variable "admin_role_arns" {
  description = "IAM role/user ARNs that should receive EKS cluster-admin access via Access Entries."
  type        = list(string)
  default     = []
}

# ---------------------------------------------------------------------------
# Node Groups
# ---------------------------------------------------------------------------

variable "node_groups" {
  description = "Map of EKS managed node group configurations."
  type = map(object({
    min_size       = number
    max_size       = number
    desired_size   = number
    instance_types = list(string)
    capacity_type  = string # ON_DEMAND | SPOT
    disk_size      = number
    labels         = map(string)
    taints = list(object({
      key    = string
      value  = string
      effect = string # NO_SCHEDULE | NO_EXECUTE | PREFER_NO_SCHEDULE
    }))
  }))

  default = {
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
}

# ---------------------------------------------------------------------------
# EKS Add-ons
# ---------------------------------------------------------------------------

variable "enable_cluster_addons" {
  description = "Whether to install EKS managed add-ons."
  type        = bool
  default     = true
}

variable "coredns_version" {
  description = "CoreDNS add-on version. Leave empty to use the default for the K8s version."
  type        = string
  default     = ""
}

variable "kube_proxy_version" {
  description = "kube-proxy add-on version. Leave empty to use the default."
  type        = string
  default     = ""
}

variable "vpc_cni_version" {
  description = "VPC CNI add-on version. Leave empty to use the default."
  type        = string
  default     = ""
}

variable "ebs_csi_driver_version" {
  description = "AWS EBS CSI driver add-on version. Leave empty to use the default."
  type        = string
  default     = ""
}
