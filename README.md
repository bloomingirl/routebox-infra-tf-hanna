# RouteBox Cloud Infrastructure

**Production AWS infrastructure for the RouteBox logistics platform—defined, versioned, and deployed with Terraform.**

This repository contains the Infrastructure-as-Code (IaC) for provisioning and managing RouteBox's AWS cloud resources. It implements cloud-native best practices including modular resource definitions, environment separation, and automated state management.

## RouteBox Platform

This repository is one component of the RouteBox platform.

The platform is split across five repositories:

- **[routebox-infra-tf-hanna](https://github.com/hannamarusych/routebox-infra-tf-hanna)** (this repository) — AWS infrastructure-as-code with Terraform: modular resources, environment separation, and state management.
- **[routebox-shipments-api-hanna](https://github.com/hannamarusych/routebox-shipments-api-hanna)** — customer-facing REST service that owns the shipment lifecycle (create, read, update, webhook delivery).
- **[routebox-tracking-events-hanna](https://github.com/hannamarusych/routebox-tracking-events-hanna)** — carrier webhook ingestion service that validates, deduplicates, and persists status events from UPS, FedEx, DHL, USPS, and regional carriers.
- **[routebox-route-optimizer-hanna](https://github.com/hannamarusych/routebox-route-optimizer-hanna)** — queue-driven route-calculation worker that solves multi-stop vehicle routing with Google OR-Tools as a horizontally scalable background process.
- **[routebox-ops-console-hanna](https://github.com/hannamarusych/routebox-ops-console-hanna)** — internal admin dashboard (Rails) for support, billing, and operations staff to manage tenants and investigate shipments.

---


## 📋 What is RouteBox?

RouteBox is a distributed logistics optimization platform. This repository manages the **cloud infrastructure layer** that powers:

- **Shipments API** – Core shipment lifecycle management
- **Tracking Events** – Real-time event ingestion & streaming  
- **Route Optimizer** – ML-driven route optimization
- **Operations Console** – Admin dashboards & operational oversight

See the [RouteBox Platform Overview](#) for the full system architecture.

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    AWS Account (Development)                 │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │         VPC (10.0.0.0/16)                             │   │
│  │  ┌────────────────────────────────────────────────┐  │   │
│  │  │  Public Subnets (NAT, ALB)                     │  │   │
│  │  └────────────────────────────────────────────────┘  │   │
│  │  ┌────────────────────────────────────────────────┐  │   │
│  │  │  Private Subnets (ECS Tasks, RDS)             │  │   │
│  │  └────────────────────────────────────────────────┘  │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

### Infrastructure Modules

| Module | Purpose | Status |
|--------|---------|--------|
| **network** | AWS VPC, subnets, routing, security groups | ✅ Implemented |
| **compute** | ECS clusters, task definitions, load balancing | 📋 Planned |
| **database** | RDS PostgreSQL, backup, parameter groups | 📋 Planned |
| **observability** | CloudWatch, application logging, dashboards | 📋 Planned |

---

## 📁 Directory Structure

```
.
├── README.md                          # This file
├── ARCHITECTURE.md                    # Detailed infrastructure design
├── .gitignore                         # Terraform-specific exclusions
├── .terraform-version                 # Terraform version constraint
│
├── network/                           # Core networking module (reusable)
│   ├── main.tf                        # VPC & networking resource definitions
│   ├── variables.tf                   # Input variables (CIDR, tags)
│   ├── outputs.tf                     # Exported values for other modules
│   └── README.md                      # Module documentation
│
├── enviroments/                       # Environment-specific configurations
│   ├── dev/                           # Development environment
│   │   ├── main.tf                    # Environment setup & module calls
│   │   ├── terraform.tf               # Provider & backend configuration
│   │   ├── variables.tf               # Environment variables
│   │   ├── outputs.tf                 # Environment outputs
│   │   ├── dev.auto.tfvars            # Dev-specific variable values
│   │   ├── terraform.tfstate*         # State file (git-ignored)
│   │   └── .terraform/*               # Cached modules (git-ignored)
│   │
│   ├── staging/                       # Staging environment (future)
│   └── prod/                          # Production environment (future)
│
└── docs/                              # Additional documentation
    ├── DEPLOYMENT.md                  # Step-by-step deployment guide
    ├── STATE_MANAGEMENT.md            # Terraform state best practices
    └── TROUBLESHOOTING.md             # Common issues & solutions
```

---

## 🚀 Quick Start

### Prerequisites

- **Terraform** `>= 1.0` ([install](https://www.terraform.io/downloads))
- **AWS CLI** v2 ([install](https://aws.amazon.com/cli/))
- **AWS Account** with appropriate IAM permissions
- **Configured AWS Credentials**

```bash
# Verify AWS credentials are configured
aws sts get-caller-identity
```

### Deployment

```bash
# 1. Navigate to the desired environment
cd enviroments/dev

# 2. Initialize Terraform (downloads providers & modules)
terraform init

# 3. Validate configuration
terraform validate

# 4. Review planned changes
terraform plan

# 5. Apply infrastructure
terraform apply

# 6. Export outputs for downstream services
terraform output -json > outputs.json
```

### Cleanup

```bash
cd enviroments/dev
terraform destroy
```

---

## 🔧 Configuration

### Variable Precedence

Terraform loads variables in this order (later overrides earlier):

1. **Defaults in `variables.tf`**
2. **`*.tfvars` files** (including `dev.auto.tfvars`)
3. **CLI arguments** (`-var "key=value"`)
4. **Environment variables** (`TF_VAR_key=value`)

### Development Environment Variables

```hcl
# enviroments/dev/dev.auto.tfvars
root_cidr_block = "10.0.0.0/16"          # VPC CIDR block
root_tag_name   = "routebox-dev-vpc"     # Resource naming prefix
```

Edit `enviroments/dev/dev.auto.tfvars` to customize your development environment.

---

## 📊 State Management

Terraform maintains infrastructure state in `terraform.tfstate` (local by default).

### Local State (Current)
✅ Suitable for development & learning  
❌ Not recommended for teams or production

### Remote State (Recommended)
To enable remote state (S3 + DynamoDB locking):

```hcl
# enviroments/dev/terraform.tf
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

**Setup remote state:**
```bash
cd enviroments/dev
terraform init -migrate-state
```

See [State Management Guide](docs/STATE_MANAGEMENT.md) for details.

---

## 🔐 Security

### Best Practices Implemented

- ✅ Variables for all sensitive values (no hardcoded secrets)
- ✅ `.gitignore` excludes state files & secrets
- ✅ Environment separation (dev/staging/prod)
- ✅ Tags for resource tracking & cost allocation

### Secrets Management

**Do not commit sensitive values.** Use one of:

1. **AWS Secrets Manager** – Reference in Terraform with `aws_secretsmanager_secret`
2. **Environment variables** – `TF_VAR_*` prefix (loaded at runtime)
3. **`.tfvars` files** – Add to `.gitignore`, populate per-environment

Example:
```bash
export TF_VAR_db_password="$(aws secretsmanager get-secret-value --secret-id db-password --query SecretString --output text)"
terraform apply
```

---

## 📖 Documentation

- [**ARCHITECTURE.md**](ARCHITECTURE.md) – Deep dive into infrastructure design decisions
- [**DEPLOYMENT.md**](docs/DEPLOYMENT.md) – Complete deployment walkthrough
- [**STATE_MANAGEMENT.md**](docs/STATE_MANAGEMENT.md) – Terraform state best practices
- [**TROUBLESHOOTING.md**](docs/TROUBLESHOOTING.md) – Common issues & fixes

---

## 🧪 Testing & Validation

### Local Validation

```bash
cd enviroments/dev
terraform validate       # Syntax & configuration
terraform fmt -check    # Code formatting
terraform plan          # Dry-run (shows changes without applying)
```

### Terraform Linting (Optional)

Install [TFLint](https://github.com/terraform-linters/tflint):

```bash
tflint --init
tflint
```

---

## 🔄 CI/CD Integration

This repo is designed to integrate with GitHub Actions for automated validation & deployment.

Suggested workflow:
- **On PR**: Validate, lint, and plan
- **On merge to main**: Apply to development
- **Manual approval**: Deploy to staging/production

See `.github/workflows/` for pipeline definitions (coming soon).

---

## 📊 Monitoring & Logging

All resources are tagged for CloudWatch cost allocation:

```hcl
tags = {
  Name        = "routebox-dev-vpc"
  Environment = "dev"
  ManagedBy   = "Terraform"
  Project     = "RouteBox"
}
```

View costs by environment:
```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-01-01,End=2026-01-31 \
  --granularity MONTHLY \
  --metrics "BlendedCost" \
  --group-by Type=DIMENSION,Key=TAG_Environment
```

---

## 🤝 Contributing

### Workflow

1. Create a feature branch: `git checkout -b feature/add-rds-module`
2. Make changes and validate: `terraform validate && terraform fmt`
3. Plan & test in dev environment
4. Submit PR with plan output
5. After review, merge and auto-deploy to dev

### Code Standards

- Use consistent naming: `aws_resource_type` with descriptive suffixes
- Document all variables with `description` and `type`
- Use `locals` for computed values and resource naming
- Tag all resources with environment context
- Keep modules focused (single responsibility)

---

## 🆘 Troubleshooting

### Common Issues

**"Error: Error acquiring the state lock"**
```bash
# Force unlock (use with caution)
terraform force-unlock <LOCK_ID>
```

**"No valid credential sources found"**
```bash
# Ensure AWS credentials are configured
aws configure
aws sts get-caller-identity
```

**"Module not found"**
```bash
# Reinitialize to download modules
terraform init -upgrade
```

See [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) for more solutions.

---

## 📈 Roadmap

- [ ] Implement compute module (ECS, ALB)
- [ ] Add database module (RDS PostgreSQL)
- [ ] Setup remote state backend (S3 + DynamoDB)
- [ ] Create GitHub Actions CI/CD pipeline
- [ ] Add monitoring & alerting (CloudWatch)
- [ ] Implement multi-region deployment
- [ ] Add disaster recovery configuration

---

## 📝 License

This repository is part of the RouteBox platform. See `LICENSE` for details.

---

## 📧 Support

For infrastructure issues or questions:
- **Issues**: [GitHub Issues](https://github.com/hannamarusych/routebox-infra-tf-hanna/issues)
- **Discussions**: [GitHub Discussions](https://github.com/hannamarusych/routebox-infra-tf-hanna/discussions)
- **Documentation**: See `docs/` directory

---

**Last updated:** 2026-08-07  
**Terraform Version:** 1.0+  
**AWS Provider:** ~> 5.0  
**Status:** 🟡 Development (Foundation modules ready, compute/database in progress)
