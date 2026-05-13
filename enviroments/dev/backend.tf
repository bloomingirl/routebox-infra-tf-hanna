terraform {
  backend "s3" {
    bucket       = "devbucket-745791801426"
    key          = "routebox/dev/network/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}
