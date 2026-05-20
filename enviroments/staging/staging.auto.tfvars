environment = "staging"

vpc_cidr             = "10.20.0.0/16"
public_subnet_cidrs  = ["10.20.0.0/22", "10.20.4.0/22", "10.20.8.0/22"]
private_subnet_cidrs = ["10.20.16.0/20", "10.20.32.0/20", "10.20.48.0/20"]

cost_center        = "platform-staging"
enable_nat_gateway = false

# EKS node group
# Recommended upgrade path: m7g.large (Graviton, arm64 images required)
# node_instance_types = ["m7g.large"]
node_instance_types = ["t3.medium"]
node_disk_size      = 20
node_min_size       = 2
node_max_size       = 5
node_desired_size   = 2
admin_role_arn      = "arn:aws:iam::467021296866:role/aws-reserved/sso.amazonaws.com/AWSReservedSSO_AdministratorAccess_6060c1ed5f88778c"
