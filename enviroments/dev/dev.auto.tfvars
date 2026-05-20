environment = "dev"

vpc_cidr             = "10.10.0.0/16"
public_subnet_cidrs  = ["10.10.0.0/22", "10.10.4.0/22", "10.10.8.0/22"]
private_subnet_cidrs = ["10.10.16.0/20", "10.10.32.0/20", "10.10.48.0/20"]

cost_center        = "platform-dev"
enable_nat_gateway = false

# EKS node group
# Recommended upgrade path: m7g.large (Graviton, arm64 images required)
# node_instance_types = ["m7g.large"]
node_instance_types = ["t3.medium"]
node_disk_size      = 20
node_min_size       = 1
node_max_size       = 3
node_desired_size   = 1
admin_role_arn      = "arn:aws:iam::745791801426:role/aws-reserved/sso.amazonaws.com/AWSReservedSSO_AdministratorAccess_181ba45118ab2a8d"
