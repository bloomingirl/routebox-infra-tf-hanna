# network module

Terraform module porting the `routebox-infra/cfn/network/` CloudFormation stack.

Creates the baseline network layer for one Routebox environment: a VPC with three public and three private subnets spread across three availability zones, an internet gateway, a single NAT gateway, route tables, and the four default security groups that other stacks reference.

---

## Resources created

| Resource | Description |
|---|---|
| `aws_vpc.main` | VPC, DNS support + hostnames enabled |
| `aws_internet_gateway.main` | Attached to the VPC (replaces CFN `InternetGateway` + `IgwAttachment`) |
| `aws_subnet.public` (×3) | Public subnets keyed by AZ letter a/b/c; `map_public_ip_on_launch = true` |
| `aws_subnet.private` (×3) | Private subnets keyed by AZ letter a/b/c |
| `aws_eip.nat` | Elastic IP for the NAT gateway |
| `aws_nat_gateway.main` | Single NAT gateway in public subnet a |
| `aws_route_table.public` | Public route table; 0.0.0.0/0 → IGW |
| `aws_route_table.private` | Private route table; 0.0.0.0/0 → NAT |
| `aws_route_table_association` (×6) | Associates each subnet with its route table |
| `aws_security_group.alb` | Public ALB SG; 80/443 from 0.0.0.0/0 |
| `aws_security_group.ecs_service` | ECS task SG; all ports from ALB SG |
| `aws_security_group.rds` | RDS Postgres SG; 5432 from ECS and Jenkins SGs |
| `aws_security_group.jenkins` | Jenkins EC2 SG; 8080 from VPC CIDR |
| `aws_vpc_security_group_ingress_rule` (×5) | Separate ingress rules (required for cross-SG refs to avoid cycles) |
| `aws_vpc_security_group_egress_rule` (×4) | Explicit allow-all egress to preserve AWS default behavior |

---

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `environment` | `string` | — | One of `dev`, `staging`, `prod`. Validated. |
| `vpc_cidr` | `string` | — | CIDR block for the VPC (e.g. `10.10.0.0/16`). Validated as a valid CIDR. |
| `public_subnet_cidrs` | `list(string)` | — | Exactly 3 CIDRs for public subnets, index 0/1/2 → AZ a/b/c. |
| `private_subnet_cidrs` | `list(string)` | — | Exactly 3 CIDRs for private subnets, index 0/1/2 → AZ a/b/c. |
| `cost_center` | `string` | `"platform"` | Billing tag applied to all resources via the provider's `default_tags`. |

---

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | VPC ID |
| `vpc_cidr_block` | VPC CIDR block |
| `public_subnet_ids` | List of 3 public subnet IDs [a, b, c] |
| `private_subnet_ids` | List of 3 private subnet IDs [a, b, c] |
| `public_subnet_1_id` | Public subnet ID in AZ a (CFN: `routebox-<env>-public-subnet-1`) |
| `public_subnet_2_id` | Public subnet ID in AZ b |
| `public_subnet_3_id` | Public subnet ID in AZ c |
| `private_subnet_1_id` | Private subnet ID in AZ a (CFN: `routebox-<env>-private-subnet-1`) |
| `private_subnet_2_id` | Private subnet ID in AZ b |
| `private_subnet_3_id` | Private subnet ID in AZ c |
| `alb_security_group_id` | ALB security group ID |
| `ecs_service_security_group_id` | ECS service security group ID |
| `rds_security_group_id` | RDS security group ID |
| `jenkins_security_group_id` | Jenkins security group ID |

---

## Operational notes

### Single NAT gateway (SPOF)

The module provisions **one** NAT gateway in public subnet a. This was a deliberate cost reduction: the original CloudFormation stack had three NAT gateways (one per AZ), but they were collapsed to one. Private subnets in AZ b and c route through the single gateway in AZ a. If that AZ or gateway becomes unavailable, all private egress stops. Restoring HA would require adding `aws_eip` + `aws_nat_gateway` resources for AZ b and c, and a separate route table per AZ.

### Grandfathered CloudFormation exports — not reproduced here

The original CFN template exports two values under legacy names that predate the `routebox-<env>-<resource>` convention:

- `${env}-vpc` (VPC ID)
- `${env}-subnet-private-a` (private subnet in AZ a)

These names are still imported by `rds` and `ecs-cluster` stacks via `!ImportValue`. **This module does not produce CloudFormation exports.** Terraform outputs cannot be consumed by `!ImportValue`. Consumer stacks that rely on these grandfathered export names must migrate off them (or be ported to Terraform) before this module can replace the CFN network stack in any environment.

### Tags

Resources are tagged as follows:

- `Environment` — set via the provider's `default_tags` block in each env directory.
- `ManagedBy` — set to `"terraform"` via `default_tags` (was `"cloudformation"` in the CFN stack).
- `CostCenter` — set via `default_tags`.
- `Name` — set per-resource inside this module, following the pattern `routebox-<env>-<resource>`.
- `Tier` — set on subnets: `"public"` or `"private"`.

### Jenkins SSH bastion TODO

The Jenkins security group (`aws_security_group.jenkins`) has a TODO comment for an SSH ingress rule from a bastion CIDR. This was also a TODO in the original CFN template (`GroupDescription: "Jenkins EC2. 8080 from VPC, 22 from bastion CIDR (TODO)."`). The rule is not implemented here.

### ECS broad ingress port range

The ECS service security group allows TCP ports 0–65535 from the ALB security group. This mirrors the original CFN template exactly. The CFN template itself notes: *"Tightened per-service in the task SG would be better."* This is preserved verbatim in this migration; tightening is a follow-up concern.
