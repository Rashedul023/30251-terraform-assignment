resource "aws_ssm_parameter" "app" {
  for_each = var.enable_ssm_parameters ? var.ssm_parameters : {} #error

  name  = "/${var.project}/${var.environment}/${each.key}"
  type  = "String"
  value = each.value
  tags  = local.common_tags
}
