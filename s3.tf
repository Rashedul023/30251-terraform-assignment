# Terraform only accepts a literal true/false in lifecycle.prevent_destroy (not a
# variable), so there are two versions of the bucket and count creates exactly one.
resource "aws_s3_bucket" "app" {
  count         = var.prevent_destroy ? 0 : 1
  bucket        = local.names.app_bucket
  force_destroy = true
  tags          = local.common_tags
}

resource "aws_s3_bucket" "app_protected" {
  count  = var.prevent_destroy ? 1 : 0
  bucket = local.names.app_bucket
  tags   = local.common_tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_ownership_controls" "app" {
  bucket = local.bucket_id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "app" {
  bucket                  = local.bucket_id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "app" {
  bucket = local.bucket_id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "app" {
  count  = var.enable_lifecycle_rule ? 1 : 0
  bucket = local.bucket_id

  dynamic "rule" {
    for_each = var.enable_lifecycle_rule ? [1] : []
    content {
      id     = "expire-old-objects"
      status = "Enabled"

      filter {}

      expiration {
        days = var.lifecycle_expiration_days
      }
    }
  }

  depends_on = [aws_s3_bucket_versioning.app]
}
