locals {
  data_bucket_domain    = local.prod ? "data.${var.base_domain}" : "data.staging.${var.base_domain}"
  data_bucket_origin_id = "${local.data_bucket_name}-origin"
}

resource "aws_acm_certificate" "data_bucket_domain" {
  domain_name       = local.data_bucket_domain
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate_validation" "data_bucket_domain_validation" {
  certificate_arn = aws_acm_certificate.data_bucket_domain.arn
}

resource "aws_cloudfront_origin_access_control" "data" {
  name                              = "CloudFront S3 OAC"
  description                       = "CloudFront S3 OAC"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "main" {
  origin {
    domain_name              = aws_s3_bucket.data.bucket_regional_domain_name
    origin_id                = local.data_bucket_origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.data.id
  }

  enabled         = true
  is_ipv6_enabled = true
  aliases         = [local.data_bucket_domain]
  price_class     = local.prod ? "PriceClass_All" : "PriceClass_200"

  default_cache_behavior {
    allowed_methods  = ["HEAD", "GET", "OPTIONS"]
    cached_methods   = ["HEAD", "GET", "OPTIONS"]
    target_origin_id = local.data_bucket_origin_id

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    response_headers_policy_id = aws_cloudfront_response_headers_policy.cors.id
    viewer_protocol_policy     = "redirect-to-https"
  }

  viewer_certificate {
    acm_certificate_arn = aws_acm_certificate.data_bucket_domain.arn
    ssl_support_method  = "sni-only"
  }

  restrictions {
    geo_restriction {
      locations        = []
      restriction_type = "none"
    }
  }
}

resource "aws_cloudfront_response_headers_policy" "cors" {
  name = "cors"

  cors_config {
    access_control_allow_credentials = false
    origin_override                  = true

    access_control_allow_methods {
      items = ["GET"]
    }

    access_control_allow_headers {
      items = ["*"]
    }

    access_control_allow_origins {
      items = ["*"]
    }
  }
}
