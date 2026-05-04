locals {
  cluster_name = "${var.project_name}-${var.environment}-eks"

  # Select the requested number of AZs from the region
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  # Private subnets: first half of the address space (higher bits)
  private_subnet_cidrs = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 4, i)]

  # Public subnets: second half
  public_subnet_cidrs = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 4, i + var.az_count)]

  # Common tag map used across resources
  tags = {
    Project     = var.project_name
    Environment = var.environment
    ClusterName = local.cluster_name
  }
}
