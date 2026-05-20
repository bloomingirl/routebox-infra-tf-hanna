terraform {
  backend "s3" {
    bucket       = "stage-bucket-467021296866"
    key          = "routebox/staging/network/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}
