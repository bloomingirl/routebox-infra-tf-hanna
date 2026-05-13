output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "VPC CIDR block."
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "List of 3 public subnet IDs in AZ order a/b/c."
  value       = [for l in local.az_letters : aws_subnet.public[l].id]
}

output "private_subnet_ids" {
  description = "List of 3 private subnet IDs in AZ order a/b/c."
  value       = [for l in local.az_letters : aws_subnet.private[l].id]
}

# Individual subnet IDs for parity with the CFN exports.
output "public_subnet_1_id" {
  description = "Public subnet ID in AZ a (maps to CFN PublicSubnet1 / routebox-<env>-public-subnet-1)."
  value       = aws_subnet.public["a"].id
}

output "public_subnet_2_id" {
  description = "Public subnet ID in AZ b."
  value       = aws_subnet.public["b"].id
}

output "public_subnet_3_id" {
  description = "Public subnet ID in AZ c."
  value       = aws_subnet.public["c"].id
}

output "private_subnet_1_id" {
  description = "Private subnet ID in AZ a (maps to CFN PrivateSubnet1 / routebox-<env>-private-subnet-1)."
  value       = aws_subnet.private["a"].id
}

output "private_subnet_2_id" {
  description = "Private subnet ID in AZ b."
  value       = aws_subnet.private["b"].id
}

output "private_subnet_3_id" {
  description = "Private subnet ID in AZ c."
  value       = aws_subnet.private["c"].id
}

output "alb_security_group_id" {
  description = "Security group ID for the public ALB."
  value       = aws_security_group.alb.id
}

output "ecs_service_security_group_id" {
  description = "Security group ID for ECS service tasks."
  value       = aws_security_group.ecs_service.id
}

output "rds_security_group_id" {
  description = "Security group ID for the RDS Postgres instance."
  value       = aws_security_group.rds.id
}

output "jenkins_security_group_id" {
  description = "Security group ID for the Jenkins EC2 instance."
  value       = aws_security_group.jenkins.id
}
