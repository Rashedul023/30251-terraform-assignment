terraform {
  backend "s3" {
    bucket       = "bjit-30251-tfstate-apse2"
    key          = "tfassign/dev/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
