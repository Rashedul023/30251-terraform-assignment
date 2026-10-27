environment = "dev"
company     = "bjit"
employee_id = "30251"
project     = "tfassign"
aws_region  = "ap-southeast-2"

enable_versioning         = false
enable_dynamodb           = true
enable_iam_role           = true
enable_ssm_parameters     = true
enable_cloudwatch_logs    = true
enable_lifecycle_rule     = true
enable_ec2_test_instance  = false
prevent_destroy           = false
lifecycle_expiration_days = 7 #error

allowed_cidr_blocks = ["10.0.0.0/16"] #error

ssm_parameters = {
  app_name     = "terraform-training"
  log_level    = "INFO"
  feature_flag = "true"
}

log_groups = {
  app    = 7 #error
  worker = 7
}

tags = {
  Owner      = "Md-Rashedul-Islam"
  CostCenter = "training"
  ManagedBy  = "terraform"
}
