# routebox-infra-tf

Terraform migration of [routebox-infra](https://github.com/312school/routebox-infra-hanna) (CloudFormation).

## Status: migration in progress

Only the `network` stack has been ported. The other five stacks (`iam`, `ecs-cluster`, `rds`, `ecr`, `secrets-bootstrap`) remain on CloudFormation in `routebox-infra`.

## Structure

```
.
├── network/                   ← reusable module (one instance per env)
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── README.md              ← inputs, outputs, operational notes
└── enviroments/
    ├── dev/
    │   ├── main.tf            ← provider + module "network" call
    │   ├── variables.tf
    │   ├── outputs.tf
    │   ├── versions.tf
    │   ├── backend.tf         ← S3 backend (TODO: fill in before first apply)
    │   └── dev.tfvars
    ├── staging/
    │   └── ...
    └── prod/
        └── ...
```

## Using an environment

```
cd enviroments/<env>
terraform init -backend=false          # skips backend; useful for validate/plan dry-run
terraform validate
terraform plan -var-file=<env>.tfvars
```

For a real apply, fill in `backend.tf` first and run `terraform init`.

## ⚠ Cutover not yet done

Applying any of these configurations against an AWS account where the CloudFormation `routebox-network-<env>` stack already exists will **create parallel resources** — it will not adopt the existing ones. The Terraform state is empty; it has no knowledge of the CFN-managed VPC, subnets, or security groups.

Before cutting over:

1. Decide on the S3 backend bucket + DynamoDB lock table, fill in `enviroments/<env>/backend.tf`.
2. Write `terraform import` blocks (or use `terraform import` CLI) to pull the existing AWS resources into TF state.
3. Coordinate the migration of consumer stacks off the grandfathered CloudFormation exports (`${env}-vpc`, `${env}-subnet-private-a`) — see `network/README.md`.

## Tags

All resources are tagged with `Environment`, `ManagedBy = "terraform"`, and `CostCenter` via the provider's `default_tags` block. The `ManagedBy` value changes from `cloudformation` to `terraform` as part of this migration.
