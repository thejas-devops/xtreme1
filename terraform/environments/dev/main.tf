data "aws_availability_zones" "available" {
  state = "available"
}

module "vpc" {
  source = "../../modules/vpc"

  project_name = "xtreme1"
  environment  = "dev"

  vpc_cidr = "10.0.0.0/16"

  availability_zones = slice(
    data.aws_availability_zones.available.names,
    0,
    2
  )

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]
}
# --------------------------------------------------
# EKS SUBNET TAGS
# --------------------------------------------------

resource "aws_ec2_tag" "eks_cluster_subnets" {
  for_each = toset(concat(
    module.vpc.public_subnet_ids,
    module.vpc.private_subnet_ids
  ))

  resource_id = each.value
  key         = "kubernetes.io/cluster/xtreme1-dev-eks"
  value       = "shared"
}

# --------------------------------------------------
# EKS MODULE
# --------------------------------------------------

module "eks" {
  source = "../../modules/eks"

  project_name       = "xtreme1"
  environment        = "dev"
  cluster_name       = "xtreme1-dev-eks"
  kubernetes_version = "1.37"

  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids

  admin_cidr = "13.233.121.243/32"

  node_instance_types = ["c7i.large"]

  node_desired_size = 1
  node_min_size     = 1
  node_max_size     = 2

  depends_on = [
    aws_ec2_tag.eks_cluster_subnets
  ]
}
