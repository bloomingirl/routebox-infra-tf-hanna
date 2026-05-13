terraform {
  backend "s3" {
    bucket       = "prodbucket-928743258620"
    key          = "routebox/prod/network/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}
