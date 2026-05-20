provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "terraform"
      CostCenter  = var.cost_center
    }
  }
}

module "network" {
  source = "../../network"

  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  cost_center          = var.cost_center
  enable_nat_gateway   = var.enable_nat_gateway
}

module "eks" {
  source = "../../eks"

  cluster_name        = "routebox-${var.environment}"
  subnet_ids          = module.network.public_subnet_ids
  node_instance_types = var.node_instance_types
  node_disk_size      = var.node_disk_size
  node_min_size       = var.node_min_size
  node_max_size       = var.node_max_size
  node_desired_size   = var.node_desired_size
  admin_role_arn      = var.admin_role_arn
}
