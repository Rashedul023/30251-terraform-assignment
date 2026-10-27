resource "aws_security_group" "app" {
  name        = local.names.app_sg
  description = "HTTPS from allowed CIDRs"
  vpc_id      = data.aws_vpc.default.id
  tags        = local.common_tags

  dynamic "ingress" {
    for_each = toset(var.allowed_cidr_blocks)
    content {
      description = "HTTPS from ${ingress.value}"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }
}
