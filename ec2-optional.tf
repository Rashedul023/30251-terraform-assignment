# Off by default; validation in variables.tf blocks it in prod.
resource "aws_instance" "test" {
  count                  = var.enable_ec2_test_instance ? 1 : 0
  ami                    = data.aws_ami.al2023[0].id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.app.id]
  tags                   = merge(local.common_tags, { Name = local.names.test_ec2 })
}
