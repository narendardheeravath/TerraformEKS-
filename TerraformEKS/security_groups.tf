# ---------------------------------------------------------------------------
# EKS Cluster Security Group  (control-plane ENIs)
# ---------------------------------------------------------------------------

resource "aws_security_group" "cluster" {
  name        = "${local.cluster_name}-cluster-sg"
  description = "EKS cluster control-plane security group"
  vpc_id      = aws_vpc.this.id

  tags = merge(local.tags, {
    Name = "${local.cluster_name}-cluster-sg"
  })
}

# Allow all outbound from the control plane
resource "aws_security_group_rule" "cluster_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.cluster.id
  description       = "Allow all outbound traffic from the control plane"
}

# Allow nodes to reach the API server (HTTPS)
resource "aws_security_group_rule" "cluster_ingress_nodes_443" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.nodes.id
  security_group_id        = aws_security_group.cluster.id
  description              = "Allow nodes to communicate with the API server on 443"
}

# ---------------------------------------------------------------------------
# Worker Nodes Security Group
# ---------------------------------------------------------------------------

resource "aws_security_group" "nodes" {
  name        = "${local.cluster_name}-nodes-sg"
  description = "EKS worker-nodes security group"
  vpc_id      = aws_vpc.this.id

  tags = merge(local.tags, {
    Name                                          = "${local.cluster_name}-nodes-sg"
    "kubernetes.io/cluster/${local.cluster_name}" = "owned"
  })
}

# Allow all outbound from worker nodes
resource "aws_security_group_rule" "nodes_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.nodes.id
  description       = "Allow all outbound traffic from worker nodes"
}

# Allow nodes to communicate with each other (pods, health checks, etc.)
resource "aws_security_group_rule" "nodes_ingress_self" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  source_security_group_id = aws_security_group.nodes.id
  security_group_id        = aws_security_group.nodes.id
  description              = "Allow inter-node communication (all ports)"
}

# Allow the control plane to reach nodes (kubelet API, metrics, webhook)
resource "aws_security_group_rule" "nodes_ingress_cluster" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  source_security_group_id = aws_security_group.cluster.id
  security_group_id        = aws_security_group.nodes.id
  description              = "Allow control plane to communicate with worker nodes"
}
