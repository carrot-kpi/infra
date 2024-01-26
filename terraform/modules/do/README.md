# DigitalOcean submodule

<!-- BEGIN_TF_DOCS -->

## Requirements

| Name                                                                              | Version  |
| --------------------------------------------------------------------------------- | -------- |
| <a name="requirement_digitalocean"></a> [digitalocean](#requirement_digitalocean) | >= 2.4.0 |

## Providers

| Name                                                                        | Version  |
| --------------------------------------------------------------------------- | -------- |
| <a name="provider_digitalocean"></a> [digitalocean](#provider_digitalocean) | >= 2.4.0 |

## Modules

No modules.

## Resources

| Name                                                                                                                                                                                    | Type        |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| [digitalocean_cdn.static_assets](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/cdn)                                                           | resource    |
| [digitalocean_certificate.static_assets](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/certificate)                                           | resource    |
| [digitalocean_domain.base](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/domain)                                                              | resource    |
| [digitalocean_kubernetes_cluster.main](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/kubernetes_cluster)                                      | resource    |
| [digitalocean_kubernetes_node_pool.monitoring](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/kubernetes_node_pool)                            | resource    |
| [digitalocean_project.project](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/project)                                                         | resource    |
| [digitalocean_project_resources.resources](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/project_resources)                                   | resource    |
| [digitalocean_record.alpha](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                             | resource    |
| [digitalocean_record.amazon_caa](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                        | resource    |
| [digitalocean_record.app](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                               | resource    |
| [digitalocean_record.certificate_verification](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                          | resource    |
| [digitalocean_record.data_bucket](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                       | resource    |
| [digitalocean_record.data_manager](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                      | resource    |
| [digitalocean_record.defillama_answerer](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                | resource    |
| [digitalocean_record.defillama_oracle_staging](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                          | resource    |
| [digitalocean_record.docs](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                              | resource    |
| [digitalocean_record.erc20_kpi_token_staging](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                           | resource    |
| [digitalocean_record.grafana_dashboard](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                 | resource    |
| [digitalocean_record.kubernetes_dashboard](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                              | resource    |
| [digitalocean_record.landing_page](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                      | resource    |
| [digitalocean_record.landing_page_www](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                  | resource    |
| [digitalocean_record.ui](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                                | resource    |
| [digitalocean_record.vercel_caa](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                        | resource    |
| [digitalocean_spaces_bucket.backups](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket)                                             | resource    |
| [digitalocean_spaces_bucket.log_chunks](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket)                                          | resource    |
| [digitalocean_spaces_bucket.logs_admin](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket)                                          | resource    |
| [digitalocean_spaces_bucket.logs_ruler](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket)                                          | resource    |
| [digitalocean_spaces_bucket.static_assets](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket)                                       | resource    |
| [digitalocean_spaces_bucket.tf_state](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket)                                            | resource    |
| [digitalocean_spaces_bucket_cors_configuration.static_assets](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_cors_configuration) | resource    |
| [digitalocean_spaces_bucket_object.featured_blacklisted_tokens](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)           | resource    |
| [digitalocean_spaces_bucket_object.hero_video_mp4](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)                        | resource    |
| [digitalocean_spaces_bucket_object.hero_video_webm](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)                       | resource    |
| [digitalocean_spaces_bucket_object.token_list](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)                            | resource    |
| [digitalocean_spaces_bucket_object.token_list_logo](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)                       | resource    |
| [digitalocean_kubernetes_versions.k8s_version](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/data-sources/kubernetes_versions)                          | data source |

## Inputs

| Name                                                                                                               | Description                                                                                                   | Type     | Default | Required |
| ------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------- | -------- | ------- | :------: |
| <a name="input_base_domain"></a> [base_domain](#input_base_domain)                                                 | The base domain from which the user facing services will be accessible on the internet through subdomains.    | `string` | n/a     |   yes    |
| <a name="input_cluster_ingress_ip"></a> [cluster_ingress_ip](#input_cluster_ingress_ip)                            | The IP from which the services internal to the Kubernetes cluster can be accessed.                            | `string` | n/a     |   yes    |
| <a name="input_data_bucket_cdn_dns_records"></a> [data_bucket_cdn_dns_records](#input_data_bucket_cdn_dns_records) | The DNS records to add to the base domain so that AWS can verify it and issue a certificate for it.           | `any`    | n/a     |   yes    |
| <a name="input_data_bucket_cdn_domain"></a> [data_bucket_cdn_domain](#input_data_bucket_cdn_domain)                | The domain name for the CDN that will serve the data bucket content.                                          | `any`    | n/a     |   yes    |
| <a name="input_log_retention_days"></a> [log_retention_days](#input_log_retention_days)                            | The maximum amount of days for which application logs are retained before being deleted from the logs bucket. | `number` | n/a     |   yes    |

## Outputs

| Name                                                                                                                          | Description                                                                                                 |
| ----------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| <a name="output_backups_bucket_data"></a> [backups_bucket_data](#output_backups_bucket_data)                                  | Generic data regarding the created backups bucket. Will be null in case no backups bucket has been created. |
| <a name="output_data_manager_subdomain"></a> [data_manager_subdomain](#output_data_manager_subdomain)                         | The subdomain from which the data manager service is exposed.                                               |
| <a name="output_defillama_answerer_subdomain"></a> [defillama_answerer_subdomain](#output_defillama_answerer_subdomain)       | The subdomain from which the DefiLlama answerer is exposed.                                                 |
| <a name="output_grafana_subdomain"></a> [grafana_subdomain](#output_grafana_subdomain)                                        | The subdomain from which Grafana is exposed.                                                                |
| <a name="output_k8s_cluster_credentials"></a> [k8s_cluster_credentials](#output_k8s_cluster_credentials)                      | The credentials that can be used to connect to the created Kubernetes cluster.                              |
| <a name="output_kubernetes_dashboard_subdomain"></a> [kubernetes_dashboard_subdomain](#output_kubernetes_dashboard_subdomain) | The subdomain from which the Kubernetes dashboard is exposed.                                               |
| <a name="output_log_chunks_bucket_data"></a> [log_chunks_bucket_data](#output_log_chunks_bucket_data)                         | Generic data regarding the created log chunks bucket.                                                       |
| <a name="output_logs_admin_bucket_data"></a> [logs_admin_bucket_data](#output_logs_admin_bucket_data)                         | Generic data regarding the created logs admin bucket.                                                       |
| <a name="output_logs_ruler_bucket_data"></a> [logs_ruler_bucket_data](#output_logs_ruler_bucket_data)                         | Generic data regarding the created logs ruler bucket.                                                       |

<!-- END_TF_DOCS -->
