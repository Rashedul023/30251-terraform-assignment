# one() returns null when a resource is disabled, so outputs never fail.
output "s3_bucket_name" {
  value = local.names.app_bucket
}

output "s3_bucket_arn" {
  value = local.bucket_arn
}

output "dynamodb_table_name" {
  value = one(aws_dynamodb_table.config[*].name)
}

output "iam_role_arn" {
  value = one(aws_iam_role.app[*].arn)
}

output "iam_policy_arn" {
  value = one(aws_iam_policy.app[*].arn)
}

output "ssm_parameter_names" {
  value = [for p in aws_ssm_parameter.app : p.name]
}

output "log_group_names" {
  value = [for lg in aws_cloudwatch_log_group.app : lg.name]
}

output "security_group_id" {
  value = aws_security_group.app.id
}

output "ec2_instance_id" {
  value = one(aws_instance.test[*].id)
}
