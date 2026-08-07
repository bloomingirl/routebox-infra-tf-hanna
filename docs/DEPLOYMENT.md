# Deployment Guide

  This guide walks through deploying the RouteBox infrastructure to the development environment.

  ## Prerequisites
  - Terraform >= 1.0
  - AWS CLI v2, configured with valid credentials
    - Access to the target AWS account

    ## Steps
    1. `cd enviroments/dev`
    2. `terraform init` - downloads providers and modules
    3. `terraform validate` - checks configuration syntax
    4. `terraform plan` - reviews planned changes
    5. `terraform apply` - provisions infrastructure
    6. `terraform output -json > outputs.json` - exports values for downstream services

    ## Rolling Back
    Use `terraform destroy` to tear down an environment, or `git revert` plus `terraform apply` to roll back a specific change.

    ## Promoting Across Environments
    Environments share the same module code with environment-specific `.tfvars` overrides, so promotion from dev to staging or prod is a matter of pointing Terraform at the new environment directory and reviewing the plan output before applying.
    
