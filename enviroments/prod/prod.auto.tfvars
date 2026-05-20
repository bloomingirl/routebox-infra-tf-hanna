environment = "prod"

vpc_cidr             = "10.30.0.0/16"
public_subnet_cidrs  = ["10.30.0.0/22", "10.30.4.0/22", "10.30.8.0/22"]
private_subnet_cidrs = ["10.30.16.0/20", "10.30.32.0/20", "10.30.48.0/20"]

cost_center        = "platform-prod"
enable_nat_gateway = false

# EKS node group
# Recommended upgrade path: m7g.xlarge (Graviton, arm64 images required)
# node_instance_types = ["m7g.xlarge"]
node_instance_types = ["t3.medium"]
node_disk_size      = 20
node_min_size       = 2
node_max_size       = 10
node_desired_size   = 2
admin_role_arn      = "arn:aws:iam::928743258620:role/aws-reserved/sso.amazonaws.com/AWSReservedSSO_AdministratorAccess_eacc797bbf56cf19"
