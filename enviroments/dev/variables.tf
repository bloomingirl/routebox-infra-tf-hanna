variable "aws_region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
}

variable "root_cidr_block" {
  description = "CIDR block for the VPC (e.g., 10.0.0.0/16)"
  type        = string
  validation {
    condition     = can(cidrhost(var.root_cidr_block, 0))
    error_message = "root_cidr_block must be a valid CIDR block."
  }
}

variable "root_tag_name" {
  description = "Name tag for all resources (e.g., routebox-dev-vpc)"
  type        = string
  validation {
    condition     = length(var.root_tag_name) > 0 && length(var.root_tag_name) <= 50
    error_message = "root_tag_name must be between 1 and 50 characters."
  }
}