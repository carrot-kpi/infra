locals {
  data_bucket_name = "${terraform.workspace}-carrot-data"
}

resource "aws_s3_bucket" "data" {
  bucket = local.data_bucket_name
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.data.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "deny_public_access" {
  bucket = aws_s3_bucket.data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "delete_limbo_data" {
  bucket = aws_s3_bucket.data.id

  rule {
    id     = "DeleteLimboCarrotTemplates"
    status = "Enabled"
    expiration {
      days = 14
    }
    noncurrent_version_expiration {
      noncurrent_days = 14
    }
    filter {
      and {
        tags = {
          CarrotTemplate = true
          CarrotLimbo    = true
        }
      }
    }
  }

  rule {
    id     = "DeleteLimboCarrotFiles"
    status = "Enabled"
    expiration {
      days = 1
    }
    noncurrent_version_expiration {
      noncurrent_days = 1
    }
    filter {
      and {
        tags = {
          CarrotTemplate = false
          CarrotLimbo    = true
        }
      }
    }
  }
}

resource "aws_s3_bucket_policy" "data_manager_user_and_cloudfront_access" {
  bucket = aws_s3_bucket.data.id
  policy = data.aws_iam_policy_document.data_bucket_access_policy.json
}

data "aws_iam_policy_document" "data_bucket_access_policy" {
  // allow the data-manager iam user to perform operations on the bucket
  statement {
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket",
      "s3:PutObjectTagging",
      "s3:GetObjectTagging"
    ]
    resources = [aws_s3_bucket.data.arn, "${aws_s3_bucket.data.arn}/*"]
    principals {
      type        = "AWS"
      identifiers = [aws_iam_user.data_manager.arn]
    }
  }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.data.arn}/*"]
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.main.arn]
    }
  }
}
