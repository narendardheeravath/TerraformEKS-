# ---------------------------------------------------------------------------
# CoreDNS
# ---------------------------------------------------------------------------

resource "aws_eks_addon" "coredns" {
  count = var.enable_cluster_addons ? 1 : 0

  cluster_name                = aws_eks_cluster.this.name
  addon_name                  = "coredns"
  addon_version               = var.coredns_version != "" ? var.coredns_version : null
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [aws_eks_node_group.this]
  tags       = local.tags
}

# ---------------------------------------------------------------------------
# kube-proxy
# ---------------------------------------------------------------------------

resource "aws_eks_addon" "kube_proxy" {
  count = var.enable_cluster_addons ? 1 : 0

  cluster_name                = aws_eks_cluster.this.name
  addon_name                  = "kube-proxy"
  addon_version               = var.kube_proxy_version != "" ? var.kube_proxy_version : null
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [aws_eks_node_group.this]
  tags       = local.tags
}

# ---------------------------------------------------------------------------
# VPC CNI  (manages pod IP allocation from the VPC CIDR)
# ---------------------------------------------------------------------------

resource "aws_eks_addon" "vpc_cni" {
  count = var.enable_cluster_addons ? 1 : 0

  cluster_name                = aws_eks_cluster.this.name
  addon_name                  = "vpc-cni"
  addon_version               = var.vpc_cni_version != "" ? var.vpc_cni_version : null
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [aws_eks_node_group.this]
  tags       = local.tags
}

# ---------------------------------------------------------------------------
# AWS EBS CSI Driver  (enables PersistentVolumes backed by EBS)
# ---------------------------------------------------------------------------

resource "aws_eks_addon" "ebs_csi_driver" {
  count = var.enable_cluster_addons ? 1 : 0

  cluster_name             = aws_eks_cluster.this.name
  addon_name               = "aws-ebs-csi-driver"
  addon_version            = var.ebs_csi_driver_version != "" ? var.ebs_csi_driver_version : null
  service_account_role_arn = aws_iam_role.ebs_csi_driver.arn

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [aws_eks_node_group.this]
  tags       = local.tags
}
