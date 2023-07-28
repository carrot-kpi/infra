data "aws_cloudfront_distribution" "main" {
  id = aws_cloudfront_distribution.main.id
}

output "cloudfront_distribution_domain" {
  value = aws_cloudfront_distribution.main.domain_name
}

output "static_carrot_kpi_certificate_dns_records" {
  value = aws_acm_certificate.static_carrot_kpi.domain_validation_options
}
