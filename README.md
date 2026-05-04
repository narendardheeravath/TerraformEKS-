# TerraformEKS

Terraform project that provisions a **production-ready Amazon EKS cluster** on AWS, including VPC, node groups, IAM roles with IRSA, KMS encryption, CloudWatch logging, and common EKS add-ons.

---

## Architecture

```
AWS Account
└── VPC  (10.0.0.0/16)
    ├── Public Subnets  × 3 AZs   ← NAT Gateways, Internet-facing ALBs
    └── Private Subnets × 3 AZs   ← Worker Nodes (no public IPs)
         │
         └── EKS Cluster (control plane managed by AWS)
              ├── Node Group: general  (ON_DEMAND, t3.medium × 2)
              ├── Node Group: spot     (SPOT, mixed instances × 1)
              └── Add-ons
                   ├── coredns
                   ├── kube-proxy
                   ├── vpc-cni
                   └── aws-ebs-csi-driver  (with IRSA)
```

### Key Features

| Feature | Detail |
|---------|--------|
| **KMS Encryption** | Kubernetes Secrets encrypted at rest with a CMK |
| **Control-plane Logs** | All 5 log types shipped to CloudWatch |
| **IRSA** | OIDC provider for pod-level IAM (EBS CSI + LB Controller) |
| **EKS Access Entries** | Modern API-based cluster access (no aws-auth ConfigMap edits) |
| **NAT HA** | One NAT Gateway per AZ — no single point of failure |
| **Spot support** | Second node group runs Spot instances with a taint |
| **SSM access** | Nodes have AmazonSSMManagedInstanceCore — no bastion needed |

---

## Project Structure

```
TerraformEKS/
├── versions.tf                  # Terraform + provider version constraints
├── main.tf                      # AWS provider + data sources
├── locals.tf                    # Computed local values
├── variables.tf                 # All input variables with validation
├── outputs.tf                   # Key outputs (endpoint, kubeconfig cmd, etc.)
├── vpc.tf                       # VPC, subnets, IGW, NAT GWs, route tables
├── security_groups.tf           # Cluster & node security groups + rules
├── iam.tf                       # Cluster role, node role, OIDC, IRSA roles
├── eks.tf                       # EKS cluster, KMS key, CW log group, access entries
├── node_groups.tf               # EKS managed node groups (for_each)
├── addons.tf                    # EKS add-ons (coredns, kube-proxy, vpc-cni, ebs-csi)
├── terraform.tfvars             # Default variable values (dev)
├── terraform.tfvars.example     # Annotated example for production
└── policies/
    └── aws-lb-controller-policy.json   # IAM policy for AWS LB Controller
```

---

## Prerequisites

| Tool | Minimum Version |
|------|----------------|
| Terraform | >= 1.5.0 |
| AWS CLI | >= 2.x |
| kubectl | >= 1.29 |
| Helm | >= 3.x (optional, for LB Controller) |

**IAM permissions required** — the AWS credentials used by Terraform must have permission to create: VPC, EC2, EKS, IAM, KMS, CloudWatch Logs resources.

---

## Quick Start

### 1. Configure AWS credentials

```bash
aws configure
# or
export AWS_PROFILE=myprofile
```

### 2. Clone / enter the project

```bash
cd TerraformEKS
```

### 3. Customise variables

Edit `terraform.tfvars` or copy the example:

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

Minimum changes for a real deployment:

```hcl
aws_region   = "us-east-1"
project_name = "myapp"
environment  = "prod"

# Restrict API access to your corporate IP
cluster_endpoint_public_access_cidrs = ["203.0.113.10/32"]

# Grant cluster-admin to your IAM role
admin_role_arns = ["arn:aws:iam::123456789012:role/MyRole"]
```

### 4. Initialise, plan, apply

```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

Typical apply time: **12–18 minutes** (VPC + cluster + node groups).

### 5. Configure kubectl

The `configure_kubectl` output prints the exact command:

```bash
terraform output -raw configure_kubectl | bash
# e.g.: aws eks update-kubeconfig --region us-east-1 --name myapp-dev-eks
```

### 6. Verify

```bash
kubectl get nodes
kubectl get pods -n kube-system
```

---

## Resource Inventory

| Resource | Count | Notes |
|----------|-------|-------|
| `aws_vpc` | 1 | |
| `aws_subnet` | 6 | 3 public + 3 private (default `az_count=3`) |
| `aws_nat_gateway` | 3 | One per AZ |
| `aws_eip` | 3 | For NAT gateways |
| `aws_security_group` | 2 | Cluster + nodes |
| `aws_eks_cluster` | 1 | |
| `aws_eks_node_group` | 2 | general (ON_DEMAND) + spot (SPOT) |
| `aws_eks_addon` | 4 | coredns, kube-proxy, vpc-cni, ebs-csi |
| `aws_iam_role` | 4 | Cluster, nodes, LB controller, EBS CSI |
| `aws_iam_openid_connect_provider` | 1 | For IRSA |
| `aws_kms_key` | 1 | Secrets encryption |
| `aws_cloudwatch_log_group` | 1 | Control-plane logs |

---

## Variables Reference

| Variable | Default | Description |
|----------|---------|-------------|
| `aws_region` | `us-east-1` | AWS region |
| `project_name` | `myapp` | Resource name prefix |
| `environment` | `dev` | dev / staging / prod |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR block |
| `az_count` | `3` | Number of AZs (2 or 3) |
| `kubernetes_version` | `1.29` | EKS Kubernetes version |
| `cluster_endpoint_public_access` | `true` | Enable public API endpoint |
| `cluster_endpoint_public_access_cidrs` | `["0.0.0.0/0"]` | Restrict in production |
| `cluster_log_types` | all 5 types | Control-plane log types |
| `cloudwatch_log_retention_days` | `30` | CW log retention |
| `admin_role_arns` | `[]` | IAM ARNs for cluster-admin access |
| `node_groups` | general + spot | Node group map |
| `enable_cluster_addons` | `true` | Install managed add-ons |
| `coredns_version` | `""` | Add-on version (empty = default) |
| `kube_proxy_version` | `""` | Add-on version |
| `vpc_cni_version` | `""` | Add-on version |
| `ebs_csi_driver_version` | `""` | Add-on version |

---

## Outputs Reference

| Output | Description |
|--------|-------------|
| `cluster_name` | EKS cluster name |
| `cluster_arn` | Cluster ARN |
| `cluster_endpoint` | API server URL |
| `cluster_version` | Kubernetes version |
| `cluster_certificate_authority_data` | Base64 CA data (sensitive) |
| `cluster_oidc_issuer_url` | OIDC issuer for IRSA |
| `oidc_provider_arn` | OIDC provider ARN |
| `kms_key_arn` | Secrets encryption KMS key ARN |
| `vpc_id` | VPC ID |
| `vpc_cidr_block` | VPC CIDR |
| `private_subnet_ids` | List of private subnet IDs |
| `public_subnet_ids` | List of public subnet IDs |
| `nat_gateway_public_ips` | NAT gateway EIPs |
| `cluster_role_arn` | EKS cluster IAM role ARN |
| `node_group_role_arn` | Worker node IAM role ARN |
| `aws_lb_controller_role_arn` | LB Controller IRSA role ARN |
| `ebs_csi_driver_role_arn` | EBS CSI Driver IRSA role ARN |
| `configure_kubectl` | `aws eks update-kubeconfig …` command |

---

## Install AWS Load Balancer Controller (post-apply)

After Terraform completes, install the LB Controller with Helm:

```bash
# Get the role ARN from Terraform output
LB_ROLE_ARN=$(terraform output -raw aws_lb_controller_role_arn)
CLUSTER_NAME=$(terraform output -raw cluster_name)
AWS_REGION=$(terraform output -raw aws_region 2>/dev/null || echo "us-east-1")

# Add Helm repo
helm repo add eks https://aws.github.io/eks-charts
helm repo update

# Create the service account annotated with the IRSA role
kubectl create serviceaccount aws-load-balancer-controller \
  -n kube-system \
  --save-config

kubectl annotate serviceaccount aws-load-balancer-controller \
  -n kube-system \
  eks.amazonaws.com/role-arn=$LB_ROLE_ARN

# Install
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=$CLUSTER_NAME \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller
```

---

## Cluster Autoscaler (optional)

The `general` and `spot` node groups have `lifecycle { ignore_changes = [scaling_config[0].desired_size] }` so the Cluster Autoscaler can manage replica counts without Terraform reverting them.

Install via Helm:

```bash
helm repo add autoscaler https://kubernetes.github.io/autoscaler
helm install cluster-autoscaler autoscaler/cluster-autoscaler \
  --namespace kube-system \
  --set autoDiscovery.clusterName=$(terraform output -raw cluster_name) \
  --set awsRegion=$(terraform output -raw aws_region 2>/dev/null || echo us-east-1)
```

---

## Remote State (recommended for teams)

Uncomment the `backend "s3"` block in `versions.tf`:

```hcl
backend "s3" {
  bucket         = "your-terraform-state-bucket"
  key            = "eks/terraform.tfstate"
  region         = "us-east-1"
  encrypt        = true
  dynamodb_table = "terraform-state-lock"
}
```

Create the bucket and DynamoDB table first:

```bash
aws s3api create-bucket --bucket your-terraform-state-bucket --region us-east-1
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

---

## Destroy

```bash
terraform destroy
```

> **Note:** Delete any ALBs/NLBs created by the LB Controller before destroying, otherwise the VPC destroy will fail because ENIs are still in use.

---

## Security Considerations

| Area | What's done | Recommended addition |
|------|-------------|---------------------|
| API endpoint | Public (restrict CIDRs in prod) | Set `cluster_endpoint_public_access_cidrs` to your IP |
| Secrets | KMS-encrypted | Rotate key annually |
| Nodes | Private subnets, SSM access | No SSH ports open |
| Container images | ECR read-only policy on nodes | Use image scanning |
| Network | Separate cluster + node SGs | Add network policies (Calico / Cilium) |
| Logging | All control-plane logs enabled | Enable audit log alerting |
| IRSA | Used for EBS CSI + LB Controller | Use IRSA for all service accounts |

---

## Technology Stack

| Component | Version |
|-----------|---------|
| Terraform | >= 1.5.0 |
| AWS Provider | ~> 5.0 |
| TLS Provider | ~> 4.0 |
| Kubernetes | 1.29 |
| PostgreSQL | N/A |
| Amazon Linux 2 (AL2_x86_64) | Latest (managed by AWS) |
