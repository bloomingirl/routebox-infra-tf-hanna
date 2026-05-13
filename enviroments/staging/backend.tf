terraform {
  # TODO: Fill in the bucket, key, region, and dynamodb_table before first apply.
  # Run: terraform init -backend-config="bucket=<bucket>" \
  #                     -backend-config="key=<key>" \
  #                     -backend-config="region=<region>" \
  #                     -backend-config="dynamodb_table=<table>"
  # Or populate the values below and run: terraform init
  backend "s3" {
    bucket         = "TODO-replace-with-your-tfstate-bucket"
    key            = "routebox/staging/network/terraform.tfstate"
    region         = "TODO-replace-with-your-region"
    dynamodb_table = "TODO-replace-with-your-lock-table"
    encrypt        = true
  }
}
