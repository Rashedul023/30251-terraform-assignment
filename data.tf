data "aws_vpc" "default" {
  default = true
}

# Only looked up when the optional EC2 instance is enabled.
data "aws_ami" "al2023" {
  count       = var.enable_ec2_test_instance ? 1 : 0
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}
