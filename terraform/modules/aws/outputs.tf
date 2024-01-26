output "data_bucket_data" {
  description = "Generic data regarding the created data bucket."
  value = {
    name     = aws_s3_bucket.data.bucket
    region   = aws_s3_bucket.data.region
    endpoint = aws_s3_bucket.data.bucket_regional_domain_name
  }
}

output "data_bucket_cdn_domain" {
  description = "The domain from which the data bucket CDN will serve bucket data."
  value       = aws_cloudfront_distribution.main.domain_name
}

output "data_bucket_cdn_dns_records" {
  description = "The DNS records to add to the base domain to allow a certificate to be issued by AWS to the CDN domain."
  value       = aws_acm_certificate.data_bucket_domain.domain_validation_options
}
