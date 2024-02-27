# AWS submodule

<!-- BEGIN_TF_DOCS -->

## Requirements

| Name                                                   | Version   |
| ------------------------------------------------------ | --------- |
| <a name="requirement_aws"></a> [aws](#requirement_aws) | >= 5.33.0 |

## Providers

| Name                                             | Version   |
| ------------------------------------------------ | --------- |
| <a name="provider_aws"></a> [aws](#provider_aws) | >= 5.33.0 |

## Modules

No modules.

## Resources

| Name                                                                                                                                                                     | Type        |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------- |
| [aws_acm_certificate.data_bucket_domain](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate)                                    | resource    |
| [aws_acm_certificate_validation.data_bucket_domain_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation)   | resource    |
| [aws_cloudfront_distribution.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_distribution)                                  | resource    |
| [aws_cloudfront_origin_access_control.data](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_origin_access_control)                | resource    |
| [aws_cloudfront_response_headers_policy.cors](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_response_headers_policy)            | resource    |
| [aws_iam_group.services](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group)                                                          | resource    |
| [aws_iam_group_membership.data_manager_services](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_membership)                       | resource    |
| [aws_iam_user.data_manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user)                                                        | resource    |
| [aws_s3_bucket.data](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket)                                                              | resource    |
| [aws_s3_bucket_lifecycle_configuration.delete_limbo_data](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_lifecycle_configuration) | resource    |
| [aws_s3_bucket_policy.data_manager_user_and_cloudfront_access](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy)             | resource    |
| [aws_s3_bucket_public_access_block.deny_public_access](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block)        | resource    |
| [aws_s3_bucket_versioning.versioning](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning)                                  | resource    |
| [aws_iam_policy_document.data_bucket_access_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document)                  | data source |

## Inputs

| Name                                                               | Description                                                                                                | Type     | Default | Required |
| ------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------- | -------- | ------- | :------: |
| <a name="input_base_domain"></a> [base_domain](#input_base_domain) | The base domain from which the user facing services will be accessible on the internet through subdomains. | `string` | n/a     |   yes    |

## Outputs

| Name                                                                                                                 | Description                                                                                             |
| -------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| <a name="output_data_bucket_cdn_dns_records"></a> [data_bucket_cdn_dns_records](#output_data_bucket_cdn_dns_records) | The DNS records to add to the base domain to allow a certificate to be issued by AWS to the CDN domain. |
| <a name="output_data_bucket_cdn_domain"></a> [data_bucket_cdn_domain](#output_data_bucket_cdn_domain)                | The domain from which the data bucket CDN will serve bucket data.                                       |
| <a name="output_data_bucket_data"></a> [data_bucket_data](#output_data_bucket_data)                                  | Generic data regarding the created data bucket.                                                         |

<!-- END_TF_DOCS -->
