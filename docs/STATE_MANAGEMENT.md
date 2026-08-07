# State Management

Terraform state tracks the infrastructure this repository manages.

## Current Setup: Local State
Local state is stored in `enviroments/<env>/terraform.tfstate` and is git-ignored. This is appropriate for solo development but does not support team locking or encryption at rest.

## Recommended: Remote State (S3 + DynamoDB)
For production-inspired infrastructure, state should live in an encrypted S3 bucket with DynamoDB-based locking:

```
terraform {
backend "s3" {
bucket = "routebox-tf-state-dev"
key = "dev/terraform.tfstate"
region = "us-east-1"
dynamodb_table = "terraform-locks"
encrypt = true
}
}
```

## Migrating to Remote State
1. Add the backend block above to `terraform.tf`
2. Run `terraform init -migrate-state`
3. Confirm the migration prompt
4. Verify with `terraform state list`

## Recovering a Corrupted State File
1. Restore a prior version from S3 versioning
2. Verify integrity with `terraform state list` and `terraform state show`
3. Re-apply with `terraform apply`
