resource "aws_iam_role" "app" {
  count = var.enable_iam_role ? 1 : 0
  name  = local.names.app_role
  tags  = local.common_tags

  # Trust policy: who may use this role (EC2 here)
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

# Permissions policy: S3 always, DynamoDB only when the table exists.
data "aws_iam_policy_document" "app" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]
  }

  statement {
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${local.bucket_arn}/*"]
  }

  dynamic "statement" {
    for_each = var.enable_dynamodb ? [1] : []
    content {
      actions   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:Query"]
      resources = [aws_dynamodb_table.config[0].arn] #error
    }
  }
}

resource "aws_iam_policy" "app" {
  count  = var.enable_iam_role ? 1 : 0
  name   = local.names.app_policy
  policy = data.aws_iam_policy_document.app.json
  tags   = local.common_tags
}

resource "aws_iam_role_policy_attachment" "app" {
  count      = var.enable_iam_role ? 1 : 0
  role       = aws_iam_role.app[0].name
  policy_arn = aws_iam_policy.app[0].arn
}
