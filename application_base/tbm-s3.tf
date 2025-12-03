# Local variables
locals {
  tbm-s3-bucket-name = "tbm-orch-${var.environment}-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket" "tbm-s3" {
  bucket = local.tbm-s3-bucket-name
  tags = merge(
    local.common-tags,
    {
      "Name"    = local.tbm-s3-bucket-name
      "Service" = "S3 bucket for tbm"
    },
  )
  lifecycle {
    ignore_changes = [
      grant,
      logging,
      server_side_encryption_configuration
    ]
  }
}

resource "aws_s3_bucket_logging" "logging_tbm-s3" {
  bucket = aws_s3_bucket.tbm-s3.id

  target_bucket = "logging-${var.region}-${data.aws_caller_identity.current.account_id}"
  target_prefix = "${aws_s3_bucket.tbm-s3.id}/"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "sse_tbm-s3" {
  bucket = aws_s3_bucket.tbm-s3.bucket

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "versioning_tbm-s3" {
  bucket = aws_s3_bucket.tbm-s3.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "block_public_access" {
  bucket = aws_s3_bucket.tbm-s3.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
