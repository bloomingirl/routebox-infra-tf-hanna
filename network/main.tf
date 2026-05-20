data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  az_letters      = ["a", "b", "c"]
  public_subnets  = zipmap(local.az_letters, var.public_subnet_cidrs)
  private_subnets = zipmap(local.az_letters, var.private_subnet_cidrs)
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "routebox-${var.environment}-vpc"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "routebox-${var.environment}-igw"
  }
}

resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = data.aws_availability_zones.available.names[index(local.az_letters, each.key)]
  map_public_ip_on_launch = true

  tags = {
    Name = "routebox-${var.environment}-public-${each.key}"
    Tier = "public"
  }
}

resource "aws_subnet" "private" {
  for_each = local.private_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = data.aws_availability_zones.available.names[index(local.az_letters, each.key)]
  map_public_ip_on_launch = false

  tags = {
    Name = "routebox-${var.environment}-private-${each.key}"
    Tier = "private"
  }
}

# Single NAT gateway. Cheap, but a SPOF. Originally there were three (one per AZ);
# collapsed to one to reduce cost and never put back.
resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway ? 1 : 0
  domain = "vpc"

  depends_on = [aws_internet_gateway.main]

  tags = {
    Name = "routebox-${var.environment}-nat-eip"
  }
}

resource "aws_nat_gateway" "main" {
  count         = var.enable_nat_gateway ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public["a"].id

  depends_on = [aws_internet_gateway.main]

  tags = {
    Name = "routebox-${var.environment}-nat"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "routebox-${var.environment}-public-rt"
  }
}

resource "aws_route" "public_default" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "routebox-${var.environment}-private-rt"
  }
}

resource "aws_route" "private_default" {
  count                  = var.enable_nat_gateway ? 1 : 0
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[0].id
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

resource "aws_security_group" "alb" {
  name        = "routebox-${var.environment}-alb-sg"
  description = "Routebox public ALB. Open 80/443 from the internet."
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "routebox-${var.environment}-alb-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
  description       = "HTTP from the internet (redirected to HTTPS at the listener)"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
  description       = "HTTPS from the internet"
}

resource "aws_vpc_security_group_egress_rule" "alb_all" {
  security_group_id = aws_security_group.alb.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  description       = "Allow all outbound traffic (preserves AWS default behavior)"
}

resource "aws_security_group" "ecs_service" {
  name        = "routebox-${var.environment}-ecs-sg"
  description = "Routebox ECS service tasks. Inbound from the ALB only."
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "routebox-${var.environment}-ecs-sg"
  }
}

# Cross-SG reference: ECS ingress from ALB. Kept as a separate rule (not inline)
# to avoid the Terraform cycle that inline cross-SG references create.
resource "aws_vpc_security_group_ingress_rule" "ecs_from_alb" {
  security_group_id            = aws_security_group.ecs_service.id
  ip_protocol                  = "tcp"
  from_port                    = 0
  to_port                      = 65535
  referenced_security_group_id = aws_security_group.alb.id
  description                  = "All ports from ALB. Tightened per-service in the task SG would be better."
}

resource "aws_vpc_security_group_egress_rule" "ecs_all" {
  security_group_id = aws_security_group.ecs_service.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  description       = "Allow all outbound traffic (preserves AWS default behavior)"
}

resource "aws_security_group" "rds" {
  name        = "routebox-${var.environment}-rds-sg"
  description = "Routebox RDS Postgres. 5432 from ECS tasks and Jenkins."
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "routebox-${var.environment}-rds-sg"
  }
}

# Cross-SG references: RDS ingress from ECS and Jenkins kept as separate rules.
resource "aws_vpc_security_group_ingress_rule" "rds_from_ecs" {
  security_group_id            = aws_security_group.rds.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.ecs_service.id
  description                  = "Postgres from ECS tasks"
}

resource "aws_vpc_security_group_ingress_rule" "rds_from_jenkins" {
  security_group_id            = aws_security_group.rds.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.jenkins.id
  description                  = "Postgres from Jenkins (migrations + ad-hoc)"
}

resource "aws_vpc_security_group_egress_rule" "rds_all" {
  security_group_id = aws_security_group.rds.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  description       = "Allow all outbound traffic (preserves AWS default behavior)"
}

# TODO: add ingress rule for SSH from bastion CIDR once bastion is set up.
resource "aws_security_group" "jenkins" {
  name        = "routebox-${var.environment}-jenkins-sg"
  description = "Jenkins EC2. 8080 from VPC, 22 from bastion CIDR (TODO)."
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "routebox-${var.environment}-jenkins-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "jenkins_ui" {
  security_group_id = aws_security_group.jenkins.id
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
  cidr_ipv4         = var.vpc_cidr
  description       = "Jenkins UI inside the VPC"
}

resource "aws_vpc_security_group_egress_rule" "jenkins_all" {
  security_group_id = aws_security_group.jenkins.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  description       = "Allow all outbound traffic (preserves AWS default behavior)"
}
