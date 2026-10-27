locals {
  env_short = {
    dev     = "dev"
    staging = "stg"
    prod    = "prd"
  }

  region_short = {
    ap-southeast-2 = "apse2"
  }

  # <company>-<employee_id>-<project>-<env-short>
  name_prefix = "${var.company}-${var.employee_id}-${var.project}-${local.env_short[var.environment]}"

  # Every resource name is built here, nothing is hardcoded elsewhere.
  suffix = local.region_short[var.aws_region]
  names = {
    app_bucket   = "${local.name_prefix}-app-bucket-${local.suffix}"
    config_table = "${local.name_prefix}-config-table-${local.suffix}"
    app_role     = "${local.name_prefix}-app-role-${local.suffix}"
    app_policy   = "${local.name_prefix}-app-policy-${local.suffix}"
    app_sg       = "${local.name_prefix}-app-sg-${local.suffix}"
    test_ec2     = "${local.name_prefix}-test-ec2-${local.suffix}"
  }

  common_tags = merge(var.tags, { Environment = var.environment, Project = var.project })

  # Only one of the two bucket resources exists (see s3.tf).
  bucket_id  = one(concat(aws_s3_bucket.app[*].id, aws_s3_bucket.app_protected[*].id))
  bucket_arn = one(concat(aws_s3_bucket.app[*].arn, aws_s3_bucket.app_protected[*].arn))
}
