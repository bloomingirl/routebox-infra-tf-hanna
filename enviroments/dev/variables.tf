variable "environment" {
  type        = string
  description = "Environment name passed through to the network module."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "List of 3 CIDR blocks for the public subnets."
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "List of 3 CIDR blocks for the private subnets."
}

variable "cost_center" {
  type        = string
  description = "Billing tag applied to all resources."
  default     = "platform"
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Whether to create the NAT gateway. Defaults to false."
  default     = false
}

variable "node_instance_types" {
  type        = list(string)
  description = "EC2 instance types for the EKS managed node group."
  default     = ["t3.medium"]
}

variable "node_disk_size" {
  type        = number
  description = "Root volume size in GiB for each EKS node."
  default     = 20
}

variable "node_min_size" {
  type        = number
  description = "Minimum number of EKS nodes."
}

variable "node_max_size" {
  type        = number
  description = "Maximum number of EKS nodes."
}

variable "node_desired_size" {
  type        = number
  description = "Desired number of EKS nodes."
}

variable "admin_role_arn" {
  type        = string
  description = "IAM role ARN granted cluster-admin via EKS access entry."
}
