terraform {
  required_providers {
    aws = {
      version = ">= 4.65"
    }
  }
}

resource "aws_s3_bucket" "main" {
  bucket = "carrot-kpi-main"
}

locals {
  featured_blacklisted_tokens_name = "featured-blacklisted-kpi-tokens.json"
  featured_blacklisted_tokens_path = "${path.module}/resources/${local.featured_blacklisted_tokens_name}"

  hero_video_webm_name = "hero-video.webm"
  hero_video_webm_path = "${path.module}/resources/${local.hero_video_webm_name}"

  hero_video_mp4_name = "hero-video.mp4"
  hero_video_mp4_path = "${path.module}/resources/${local.hero_video_mp4_name}"

  token_list_name = "token-list.json"
  token_list_path = "${path.module}/resources/${local.token_list_name}"

  token_list_logo_name = "token-list-logo.png"
  token_list_logo_path = "${path.module}/resources/${local.token_list_logo_name}"
}

resource "aws_s3_bucket_object" "featured_blacklisted_tokens" {
  bucket       = aws_s3_bucket.main.id
  key          = local.featured_blacklisted_tokens_name
  source       = local.featured_blacklisted_tokens_path
  content_type = "application/json"
  etag         = filemd5(local.featured_blacklisted_tokens_path)
}

resource "aws_s3_bucket_object" "hero_video_webm" {
  bucket = aws_s3_bucket.main.id
  key    = local.hero_video_webm_name
  source = local.hero_video_webm_path
  etag   = filemd5(local.hero_video_webm_path)
}

resource "aws_s3_bucket_object" "hero_video_mp4" {
  bucket = aws_s3_bucket.main.id
  key    = local.hero_video_mp4_name
  source = local.hero_video_mp4_path
  etag   = filemd5(local.hero_video_mp4_path)
}

resource "aws_s3_bucket_object" "token_list" {
  bucket = aws_s3_bucket.main.id
  key    = local.token_list_name
  source = local.token_list_path
  etag   = filemd5(local.token_list_path)
}

resource "aws_s3_bucket_object" "token_list_logo" {
  bucket = aws_s3_bucket.main.id
  key    = local.token_list_logo_name
  source = local.token_list_logo_path
  etag   = filemd5(local.token_list_logo_path)
}

resource "aws_cloudfront_origin_access_identity" "main" {
}

data "aws_iam_policy_document" "main" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.main.arn}/*"]

    principals {
      type        = "AWS"
      identifiers = [aws_cloudfront_origin_access_identity.main.iam_arn]
    }
  }

  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.main.arn]

    principals {
      type        = "AWS"
      identifiers = [aws_cloudfront_origin_access_identity.main.iam_arn]
    }
  }
}

resource "aws_s3_bucket_cors_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  cors_rule {
    allowed_methods = ["GET"]
    allowed_origins = ["*"]
    max_age_seconds = 3000
  }
}

resource "aws_s3_bucket_policy" "main" {
  bucket = aws_s3_bucket.main.id
  policy = data.aws_iam_policy_document.main.json
}

resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = false
}

resource "aws_acm_certificate" "static_carrot_kpi" {
  domain_name       = "static.carrot-kpi.dev"
  validation_method = "DNS"
}

resource "aws_acm_certificate_validation" "static_carrot_kpi" {
  certificate_arn = aws_acm_certificate.static_carrot_kpi.arn
}

resource "aws_cloudfront_response_headers_policy" "cors" {
  name = "cors"

  cors_config {
    access_control_allow_credentials = false

    access_control_allow_methods {
      items = ["GET"]
    }

    access_control_allow_headers {
      items = ["*"]
    }

    access_control_allow_origins {
      items = ["*"]
    }

    origin_override = true
  }
}

resource "aws_cloudfront_distribution" "main" {
  enabled         = true
  is_ipv6_enabled = true
  price_class     = "PriceClass_100"
  aliases         = ["static.carrot-kpi.dev"]

  origin {
    domain_name = aws_s3_bucket.main.bucket_domain_name
    origin_id   = aws_s3_bucket.main.id

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.main.cloudfront_access_identity_path
    }
  }

  default_cache_behavior {
    allowed_methods  = ["HEAD", "GET", "OPTIONS"]
    cached_methods   = ["HEAD", "GET", "OPTIONS"]
    target_origin_id = aws_s3_bucket.main.id

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    response_headers_policy_id = aws_cloudfront_response_headers_policy.cors.id
    viewer_protocol_policy     = "redirect-to-https"
    min_ttl                    = 0
    max_ttl                    = 0
    default_ttl                = 0
  }

  ordered_cache_behavior {
    path_pattern     = "/hero-video.*"
    allowed_methods  = ["HEAD", "GET", "OPTIONS"]
    cached_methods   = ["HEAD", "GET", "OPTIONS"]
    target_origin_id = aws_s3_bucket.main.id

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    response_headers_policy_id = aws_cloudfront_response_headers_policy.cors.id
    viewer_protocol_policy     = "redirect-to-https"
    min_ttl                    = 0
    max_ttl                    = 31536000
    default_ttl                = 86400
  }

  viewer_certificate {
    acm_certificate_arn = aws_acm_certificate.static_carrot_kpi.arn
    ssl_support_method  = "sni-only"
  }

  restrictions {
    geo_restriction {
      locations        = []
      restriction_type = "none"
    }
  }
}
