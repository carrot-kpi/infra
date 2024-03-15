locals {
  data_bucket_name = "carrot-data"

  featured_blacklisted_tokens_name = "featured-blacklisted-kpi-tokens.json"
  featured_blacklisted_tokens_key  = "static/${local.featured_blacklisted_tokens_name}"
  featured_blacklisted_tokens_path = "${path.module}/resources/${local.featured_blacklisted_tokens_name}"

  token_list_name = "token-list.json"
  token_list_key  = "static/${local.token_list_name}"
  token_list_path = "${path.module}/resources/${local.token_list_name}"

  token_list_logo_name = "token-list-logo.png"
  token_list_logo_key  = "static/${local.token_list_logo_name}"
  token_list_logo_path = "${path.module}/resources/${local.token_list_logo_name}"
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

resource "aws_s3_object" "featured_blacklisted_tokens" {
  bucket       = aws_s3_bucket.data.id
  key          = local.featured_blacklisted_tokens_key
  source       = local.featured_blacklisted_tokens_path
  content_type = "application/json"
  etag         = filemd5(local.featured_blacklisted_tokens_path)
}

resource "aws_s3_object" "token_list" {
  bucket       = aws_s3_bucket.data.id
  key          = local.token_list_key
  source       = local.token_list_path
  content_type = "application/json"
  etag         = filemd5(local.token_list_path)
}

resource "aws_s3_object" "token_list_logo" {
  bucket       = aws_s3_bucket.data.id
  key          = local.token_list_logo_key
  source       = local.token_list_logo_path
  content_type = "application/json"
  etag         = filemd5(local.token_list_logo_path)
}
