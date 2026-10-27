# EXAMPLE ONLY - intentionally commented out.
#
# Design: remote state in S3 (versioned + encrypted) with a DynamoDB table for
# state locking (LockID hash key). One key per environment keeps states apart:
#   dev/terraform.tfstate, staging/terraform.tfstate, prod/terraform.tfstate
#
# It is not enabled because the bucket and lock table must exist BEFORE
# `terraform init`, and this assignment must stay under the $5 limit with
# local state only.
#
# terraform {
#   backend "s3" {
#     bucket         = "bjit-30251-tfassign-tfstate-apse2"
#     key            = "dev/terraform.tfstate"   # change per environment
#     region         = "ap-southeast-2"
#     dynamodb_table = "bjit-30251-tfassign-tflock-apse2"
#     encrypt        = true
#   }
# }
