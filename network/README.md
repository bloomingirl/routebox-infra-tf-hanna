# Network Module

Core networking infrastructure module for RouteBox. Provisions AWS VPC with configurable CIDR block and tagging.

## Usage

```hcl
module "routebox_vpc" {
  source = "./network"

  cidr_block = "10.0.0.0/16"
  tag_name   = "routebox-prod-vpc"
}
```

## Inputs

| Name | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| `cidr_block` | string | Yes | — | VPC CIDR block (e.g., "10.0.0.0/16") |
| `tag_name` | string | Yes | — | Name tag for all resources |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| `vpc_id` | string | ID of the created VPC |
| `vpc_cidr` | string | CIDR block of the VPC |

## Resources Created

- `aws_vpc` – Virtual Private Cloud with DNS support

## Example

### Development VPC

```hcl
module "routebox_dev_vpc" {
  source = "./network"

  cidr_block = "10.0.0.0/16"
  tag_name   = "routebox-dev-vpc"
}
```

## Future Enhancements

- Subnets (public/private)
- Internet Gateway
- NAT Gateway
- Route tables
- Security groups
- VPC endpoints

---

**Note:** This is a foundational module. Dependent modules (compute, database) will reference the VPC created here via `vpc_id` output.