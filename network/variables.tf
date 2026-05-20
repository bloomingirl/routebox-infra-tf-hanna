variable "environment" {
  type        = string
  description = "Environment name. One of: dev, staging, prod. Drives resource names and tags."

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC. /16 in practice."

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid CIDR block (e.g. 10.10.0.0/16)."
  }
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "List of exactly 3 CIDR blocks for the public subnets, one per AZ (a/b/c)."

  validation {
    condition     = length(var.public_subnet_cidrs) == 3
    error_message = "public_subnet_cidrs must contain exactly 3 CIDR blocks."
  }
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "List of exactly 3 CIDR blocks for the private subnets, one per AZ (a/b/c)."

  validation {
    condition     = length(var.private_subnet_cidrs) == 3
    error_message = "private_subnet_cidrs must contain exactly 3 CIDR blocks."
  }
}

variable "cost_center" {
  type        = string
  description = "Tag value applied to billable resources."
  default     = "platform"
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Whether to create the NAT gateway and its EIP. Set to false to skip (saves cost; private subnets lose outbound internet)."
  default     = false
}
