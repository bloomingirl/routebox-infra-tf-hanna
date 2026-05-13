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
