# ---------------------------------------------------------------------------
# Cluster
# ---------------------------------------------------------------------------

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.this.name
}

output "cluster_arn" {
  description = "ARN of the EKS cluster."
  value       = aws_eks_cluster.this.arn
}

output "cluster_endpoint" {
  description = "EKS cluster API server endpoint."
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_version" {
  description = "Kubernetes version of the EKS cluster."
  value       = aws_eks_cluster.this.version
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for the cluster."
  value       = aws_eks_cluster.this.certificate_authority[0].data
  sensitive   = true
}

output "cluster_oidc_issuer_url" {
  description = "OIDC issuer URL for the EKS cluster (used for IRSA)."
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

output "oidc_provider_arn" {
  description = "ARN of the IAM OIDC Identity Provider."
  value       = aws_iam_openid_connect_provider.this.arn
}

output "kms_key_arn" {
  description = "ARN of the KMS key used to encrypt EKS secrets."
  value       = aws_kms_key.eks.arn
}

# ---------------------------------------------------------------------------
# Network
# ---------------------------------------------------------------------------

output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "private_subnet_ids" {
  description = "IDs of the private subnets (worker nodes)."
  value       = aws_subnet.private[*].id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets (load balancers)."
  value       = aws_subnet.public[*].id
}

output "nat_gateway_public_ips" {
  description = "Public Elastic IPs of the NAT Gateways."
  value       = aws_eip.nat[*].public_ip
}

# ---------------------------------------------------------------------------
# IAM
# ---------------------------------------------------------------------------

output "cluster_role_arn" {
  description = "ARN of the IAM role used by the EKS control plane."
  value       = aws_iam_role.cluster.arn
}

output "node_group_role_arn" {
  description = "ARN of the IAM role used by worker node groups."
  value       = aws_iam_role.nodes.arn
}

output "aws_lb_controller_role_arn" {
  description = "ARN of the IRSA role for the AWS Load Balancer Controller."
  value       = aws_iam_role.aws_lb_controller.arn
}

output "ebs_csi_driver_role_arn" {
  description = "ARN of the IRSA role for the EBS CSI Driver."
  value       = aws_iam_role.ebs_csi_driver.arn
}

# ---------------------------------------------------------------------------
# Convenience
# ---------------------------------------------------------------------------

output "configure_kubectl" {
  description = "Run this command to configure kubectl to talk to the cluster."
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.this.name}"
}
