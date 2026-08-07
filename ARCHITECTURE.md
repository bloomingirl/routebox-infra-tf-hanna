# RouteBox Infrastructure Architecture

## Overview

This document describes the design decisions, component architecture, and operational model for RouteBox's AWS infrastructure.

---

## Design Principles

### 1. **Modularity**
Each infrastructure concern (networking, compute, database, observability) is encapsulated in a separate, reusable module. This enables:
- Code reuse across environments (dev → staging → prod)
- Independent testing & deployment
- Clear responsibility boundaries

### 2. **Environment Parity**
All environments (dev/staging/prod) use identical infrastructure code with only variable overrides. This ensures:
- Reliable promotion from dev → production
- Reduced "works on my machine" issues
- Predictable behavior across environments

### 3. **Infrastructure as Code (IaC)**
All infrastructure is defined declaratively in Terraform. This provides:
- Version control for infrastructure changes
- Audit trail of who changed what and when
- Reproducible deployments
- Easy rollback and disaster recovery

### 4. **Security by Default**
- Secrets are never hardcoded; they're injected at runtime
- State files are encrypted and locked
- Network resources follow least-privilege principles
- IAM roles follow the principle of least privilege

### 5. **Cost Optimization**
- Resources are tagged by environment & project for cost tracking
- Dev environment uses spot instances & lower-cost tiers
- Auto-scaling matches capacity to demand

---

## Current Architecture

### Network Module

**Purpose:** Foundational networking infrastructure for all environments.

**Resources Provisioned:**
```
aws_vpc "main"
└─ CIDR block: parameterized (10.0.0.0/16 for dev)
└─ DNS support: enabled
└─ Tags: Name, Environment, ManagedBy, Project
```

**Inputs:**
- `cidr_block` (string) – VPC CIDR block (e.g., "10.0.0.0/16")
- `tag_name` (string) – Name tag for all resources (e.g., "routebox-dev-vpc")

**Outputs:** (Currently empty, to be expanded)
- `vpc_id` – VPC ID for downstream module references
- `vpc_cidr` – VPC CIDR block

**Design Rationale:**
- The network module is **reusable** across all environments
- A single `main.tf` defines the core resource
- `variables.tf` parameterizes all values for flexibility
- `outputs.tf` will expose values for dependent modules (compute, database)

### Development Environment

**Purpose:** Configuration & deployment target for the development environment.

**Resources:**
- Calls the `network` module with dev-specific variables
- Dev CIDR block: `10.0.0.0/16`
- Resource name prefix: `routebox-dev-vpc`

**Typical Usage:**
```bash
cd enviroments/dev
terraform init     # Download modules
terraform plan     # Review changes
terraform apply    # Deploy to AWS
```

---

## Planned Architecture

### Phase 2: Compute Module

**Goals:**
- ECS cluster for containerized services
- Application Load Balancer (ALB) for ingress
- Auto Scaling Groups for dynamic capacity

**Resources:**
```
aws_ecs_cluster
├─ aws_ecs_task_definition (Shipments API, Tracking Events, Route Optimizer)
├─ aws_ecs_service
├─ aws_lb (Application Load Balancer)
├─ aws_autoscaling_group
└─ aws_security_group (ALB ingress, task egress)
```

**Configuration:**
- Environment-specific: instance type, desired task count, health check thresholds
- Auto-scaling based on CPU/memory metrics
- ALB health checks for service availability

### Phase 3: Database Module

**Goals:**
- RDS PostgreSQL for persistent data
- Automated backups & Multi-AZ failover
- Parameter groups for dev/staging/prod tuning

**Resources:**
```
aws_db_instance
├─ Engine: PostgreSQL 15
├─ Multi-AZ: true (prod), false (dev)
├─ Backup retention: 30 days
├─ Monitoring: CloudWatch metrics
└─ Security: VPC placement, parameter group
```

**Configuration:**
- Dev: `db.t3.micro` (cost-optimized)
- Prod: `db.r5.large` (performance-optimized)
- Encryption at rest: enabled
- Automated backups: daily

### Phase 4: Observability Module

**Goals:**
- CloudWatch application logs
- Custom metrics & dashboards
- Alarms for critical thresholds

**Resources:**
```
aws_cloudwatch_log_group
├─ Retention policy: 7 days (dev), 30 days (prod)
├─ Encryption: enabled
└─ Log streams per service

aws_cloudwatch_metric_alarm
├─ CPU utilization > 80%
├─ Memory utilization > 85%
├─ ALB target health
└─ RDS storage & connections
```

---

## Network Design

### VPC Layout (Future)

```
┌─────────────────────────────────────────────────────────────┐
│  VPC: 10.0.0.0/16                                            │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Public Subnet: 10.0.1.0/24                          │   │
│  │  • NAT Gateway (for private egress)                  │   │
│  │  • Application Load Balancer                          │   │
│  │  • Internet Gateway route                            │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Private Subnet: 10.0.10.0/24 (AZ-a)                │   │
│  │  • ECS Task: Shipments API                          │   │
│  │  • ECS Task: Tracking Events                        │   │
│  │  • ECS Task: Route Optimizer                        │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Private Subnet: 10.0.11.0/24 (AZ-b)                │   │
│  │  • RDS PostgreSQL Multi-AZ standby                  │   │
│  │  • Replica services (failover)                       │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

### Security Groups (Future)

```
ALB Security Group
├─ Ingress: 0.0.0.0/0:80 → ALB
├─ Ingress: 0.0.0.0/0:443 → ALB
└─ Egress: *:* → ECS Tasks

ECS Task Security Group
├─ Ingress: ALB SG → Task ports (5000, 8080, etc.)
└─ Egress: RDS SG → PostgreSQL:5432

RDS Security Group
├─ Ingress: ECS SG → PostgreSQL:5432
└─ Egress: None (data tier, no external calls)
```

---

## Deployment Flow

### Local Development

```
1. terraform init          # Download AWS provider & modules
2. terraform validate      # Check configuration syntax
3. terraform fmt           # Auto-format code
4. terraform plan          # Review changes (dry-run)
5. terraform apply         # Deploy to AWS
6. terraform output        # Export values (VPC ID, etc.)
```

### CI/CD Pipeline (Future)

```
On PR:
  ├─ terraform validate
  ├─ terraform fmt --check
  ├─ tflint (static analysis)
  └─ terraform plan (comment plan in PR)

On Merge to main (dev):
  ├─ terraform apply (auto-approve)
  └─ Export outputs

Manual Approval (staging/prod):
  ├─ Require manual PR review
  ├─ Manual approval in GitHub Actions
  └─ terraform apply
```

---

## State Management

### Current: Local State

**File:** `enviroments/dev/terraform.tfstate` (git-ignored)

**Pros:**
- ✅ Simple for single developer
- ✅ No external dependencies

**Cons:**
- ❌ No concurrency control (team locking)
- ❌ No encryption at rest
- ❌ Manual backup responsibility
- ❌ Risk of local file corruption

### Recommended: Remote State (S3 + DynamoDB)

**Architecture:**
```
┌─────────────────────────────────────────┐
│  Developer's Machine                    │
├─────────────────────────────────────────┤
│  terraform apply                        │
│  ├─ Reads state from S3                 │
│  ├─ Acquires lock in DynamoDB           │
│  ├─ Makes changes                       │
│  ├─ Updates state in S3                 │
│  └─ Releases lock                       │
└─────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────┐
│  S3 Bucket (terraform-state-dev)        │
│  └─ terraform.tfstate (encrypted)       │
├─────────────────────────────────────────┤
│  DynamoDB Table (terraform-locks)       │
│  └─ Lock entries (prevents concurrency) │
└─────────────────────────────────────────┘
```

**Setup:**
```hcl
terraform {
  backend "s3" {
    bucket         = "routebox-tf-state-dev"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
```

---

## Variable Management

### Variable Hierarchy

Variables are resolved in this order (later overrides earlier):

1. **Defaults in `variables.tf`**
   ```hcl
   variable "cidr_block" {
     type    = string
     default = "10.0.0.0/16"   # Default
   }
   ```

2. **`.tfvars` files** (highest precedence)
   ```hcl
   # enviroments/dev/dev.auto.tfvars
   cidr_block = "10.0.0.0/16"   # Override
   ```

3. **CLI arguments**
   ```bash
   terraform apply -var "cidr_block=10.0.0.0/16"
   ```

4. **Environment variables**
   ```bash
   export TF_VAR_cidr_block="10.0.0.0/16"
   ```

### Sensitive Values

Never commit sensitive values. Use one of:

1. **AWS Secrets Manager** (recommended for production)
   ```hcl
   data "aws_secretsmanager_secret_version" "db_password" {
     secret_id = "routebox/db/password"
   }

   resource "aws_db_instance" "main" {
     password = jsondecode(data.aws_secretsmanager_secret_version.db_password.secret_string)["password"]
   }
   ```

2. **Environment variables** (for development)
   ```bash
   export TF_VAR_db_password="$(aws secretsmanager get-secret-value ...)"
   terraform apply
   ```

3. **`.tfvars` files** (git-ignored)
   ```hcl
   # enviroments/dev/.env.tfvars (git-ignored)
   db_password = "dev-password-123"
   ```

---

## Disaster Recovery

### Backup Strategy

**State File:**
- S3 versioning: enabled
- Automated backups: daily via lifecycle rules
- Encryption: AES-256 at rest

**Database (Future):**
- Automated snapshots: daily
- Backup retention: 30 days (prod), 7 days (dev)
- Cross-region replication: yes (prod)

### Recovery Procedure

**If state file is corrupted:**
```bash
# 1. Restore from S3 version history
aws s3api get-object \
  --bucket routebox-tf-state-dev \
  --key dev/terraform.tfstate \
  --version-id <VERSION_ID> \
  terraform.tfstate.backup

# 2. Verify state integrity
terraform state list
terraform state show aws_vpc.main

# 3. Re-apply
terraform apply
```

**If AWS resources are accidentally deleted:**
```bash
# Terraform will detect drift and recreate
terraform plan       # Shows: "must be created"
terraform apply      # Recreates resource
```

---

## Cost Optimization

### Resource Tagging

All resources include tags for cost tracking:
```hcl
tags = {
  Name        = "routebox-dev-vpc"
  Environment = "dev"
  ManagedBy   = "Terraform"
  Project     = "RouteBox"
}
```

### Cost Allocation

Query AWS Cost Explorer by tags:
```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-01-01,End=2026-01-31 \
  --granularity MONTHLY \
  --metrics "BlendedCost" \
  --group-by Type=DIMENSION,Key=TAG_Environment \
  --output table
```

### Environment-Specific Optimization

**Dev Environment:**
- ✅ VPC only (minimal resources)
- ✅ Spot instances (if compute added)
- ✅ 7-day log retention
- ✅ No redundancy/Multi-AZ

**Prod Environment:**
- ✅ Multi-AZ for high availability
- ✅ On-demand instances (stability)
- ✅ 30-day log retention
- ✅ Cross-region disaster recovery

---

## Security Architecture

### Network Security

**Public Subnets (Future):**
- ✅ ALB only (controlled ingress)
- ✅ NAT gateway for private egress
- ✅ Security group: port 80/443 only

**Private Subnets (Future):**
- ✅ No direct internet access
- ✅ Outbound via NAT gateway
- ✅ Security group: restricted to ALB + RDS

**Database Subnet (Future):**
- ✅ No internet access
- ✅ Accessible only from compute
- ✅ Encryption at rest enabled

### Access Control

**IAM Roles (Future):**
- ECS Task Role: S3 (logs), CloudWatch (metrics), Secrets Manager (credentials)
- RDS Enhanced Monitoring: CloudWatch Logs

**Secrets Management:**
- DB passwords: AWS Secrets Manager
- API keys: Parameter Store
- Never in code/git

### Compliance

- ✅ Resource tagging for audit
- ✅ CloudTrail logging of infrastructure changes
- ✅ Encryption by default
- ✅ VPC Flow Logs for network monitoring

---

## Future Enhancements

### 1. Multi-Region Deployment
```
┌─────────────┐         ┌─────────────┐
│   US-EAST   │         │   EU-WEST   │
│  (Primary)  │  ←──→   │ (Failover)  │
└─────────────┘         └─────────────┘
     │                        │
     ▼                        ▼
   Primary DB            Replica DB
   (Read/Write)          (Read-only)
```

### 2. Kubernetes (EKS)
Replace ECS with AWS EKS for Kubernetes orchestration:
- Better workload isolation
- Native multi-tenant support
- Ecosystem compatibility

### 3. Service Mesh (Istio)
Add Istio for:
- Canary deployments
- Traffic management
- Distributed tracing
- Circuit breaking

### 4. Infrastructure Monitoring
CloudWatch dashboards:
- VPC metrics: Flow logs, NAT gateway traffic
- Compute: ECS task CPU/memory, ALB latency
- Database: RDS connections, query performance
- Cost: Spend by environment/service

### 5. GitOps (ArgoCD)
Continuous deployment pipeline:
- Infrastructure changes via git
- Automated promotion dev → staging → prod
- Rollback via git revert

---

## References

- [Terraform AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)
- [AWS Security Best Practices](https://docs.aws.amazon.com/security/latest/userguide/)

---

**Last updated:** 2026-08-07  
**Document version:** 1.0  
**Authors:** Hanna Marusych