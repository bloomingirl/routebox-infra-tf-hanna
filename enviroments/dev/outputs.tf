output "vpc_id" {
  description = "ID of the development VPC"
  value       = module.routebox_dev_vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the development VPC"
  value       = module.routebox_dev_vpc.vpc_cidr
}

output "environment" {
  description = "Environment name"
  value       = "dev"
}

output "region" {
  description = "AWS region"
  value       = var.aws_region
}