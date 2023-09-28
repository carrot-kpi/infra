# DigitalOcean submodule

<!-- BEGIN_TF_DOCS -->

## Requirements

| Name                                                                              | Version  |
| --------------------------------------------------------------------------------- | -------- |
| <a name="requirement_digitalocean"></a> [digitalocean](#requirement_digitalocean) | >= 2.4.0 |
| <a name="requirement_random"></a> [random](#requirement_random)                   | >= 3.5.1 |

## Providers

| Name                                                                        | Version  |
| --------------------------------------------------------------------------- | -------- |
| <a name="provider_digitalocean"></a> [digitalocean](#provider_digitalocean) | >= 2.4.0 |
| <a name="provider_random"></a> [random](#provider_random)                   | >= 3.5.1 |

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
| [digitalocean_record.app](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                               | resource    |
| [digitalocean_record.defillama_answerer](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                | resource    |
| [digitalocean_record.defillama_oracle_staging](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                          | resource    |
| [digitalocean_record.docs](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                              | resource    |
| [digitalocean_record.erc20_kpi_token_staging](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                           | resource    |
| [digitalocean_record.grafana_dashboard](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                 | resource    |
| [digitalocean_record.ipfs_dnsaddr_0](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                    | resource    |
| [digitalocean_record.ipfs_dnsaddr_1](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                    | resource    |
| [digitalocean_record.ipfs_gateway](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                      | resource    |
| [digitalocean_record.landing_page](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                      | resource    |
| [digitalocean_record.landing_page_www](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                  | resource    |
| [digitalocean_record.pinning_proxy](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                     | resource    |
| [digitalocean_record.teaser](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                            | resource    |
| [digitalocean_record.ui](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                                | resource    |
| [digitalocean_record.vercel_caa](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/record)                                                        | resource    |
| [digitalocean_spaces_bucket.backups](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket)                                             | resource    |
| [digitalocean_spaces_bucket.static_assets](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket)                                       | resource    |
| [digitalocean_spaces_bucket_cors_configuration.static_assets](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_cors_configuration) | resource    |
| [digitalocean_spaces_bucket_object.featured_blacklisted_tokens](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)           | resource    |
| [digitalocean_spaces_bucket_object.hero_video_mp4](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)                        | resource    |
| [digitalocean_spaces_bucket_object.hero_video_webm](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)                       | resource    |
| [digitalocean_spaces_bucket_object.token_list](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)                            | resource    |
| [digitalocean_spaces_bucket_object.token_list_logo](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/resources/spaces_bucket_object)                       | resource    |
| [random_string.bucket_id](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string)                                                                        | resource    |
| [digitalocean_kubernetes_cluster.main](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/data-sources/kubernetes_cluster)                                   | data source |
| [digitalocean_kubernetes_versions.k8s_version](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs/data-sources/kubernetes_versions)                          | data source |

## Inputs

| Name                                                                                                                                                               | Description                                                                                                                | Type  | Default | Required |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------- | ----- | ------- | :------: |
| <a name="input_alpha_app_subdomain"></a> [alpha_app_subdomain](#input_alpha_app_subdomain)                                                                         | The subdomain from which the alpha app should be exposed (extends the base domain).                                        | `any` | n/a     |   yes    |
| <a name="input_app_subdomain"></a> [app_subdomain](#input_app_subdomain)                                                                                           | The subdomain from which the main app should be exposed (extends the base domain).                                         | `any` | n/a     |   yes    |
| <a name="input_base_domain"></a> [base_domain](#input_base_domain)                                                                                                 | The base domain from which the user facing -services will be accessible on the internet through subdomains.                | `any` | n/a     |   yes    |
| <a name="input_cluster_ingress_ip"></a> [cluster_ingress_ip](#input_cluster_ingress_ip)                                                                            | The IP from which the services internal to the Kubernetes cluster can be accessed.                                         | `any` | n/a     |   yes    |
| <a name="input_defillama_answerer_subdomain"></a> [defillama_answerer_subdomain](#input_defillama_answerer_subdomain)                                              | The subdomain from which the DefiLlama answerer's API should be exposed (extends the base domain).                         | `any` | n/a     |   yes    |
| <a name="input_documentation_subdomain"></a> [documentation_subdomain](#input_documentation_subdomain)                                                             | The subdomain from which the documentation portal should be exposed (extends the base domain).                             | `any` | n/a     |   yes    |
| <a name="input_grafana_subdomain"></a> [grafana_subdomain](#input_grafana_subdomain)                                                                               | The subdomain from which the Grafana dashoboard should be exposed (extends the base domain).                               | `any` | n/a     |   yes    |
| <a name="input_ipfs_gateway_subdomain"></a> [ipfs_gateway_subdomain](#input_ipfs_gateway_subdomain)                                                                | The subdomain from which the IPFS gateway should be exposed (extends the base domain).                                     | `any` | n/a     |   yes    |
| <a name="input_ipfs_node_0_peer_id"></a> [ipfs_node_0_peer_id](#input_ipfs_node_0_peer_id)                                                                         | An identifier for the first IPFS node in the cluster.                                                                      | `any` | n/a     |   yes    |
| <a name="input_ipfs_node_1_peer_id"></a> [ipfs_node_1_peer_id](#input_ipfs_node_1_peer_id)                                                                         | An identifier for the second IPFS node in the cluster.                                                                     | `any` | n/a     |   yes    |
| <a name="input_pinning_proxy_subdomain"></a> [pinning_proxy_subdomain](#input_pinning_proxy_subdomain)                                                             | The subdomain from which the pinning proxy's API should be exposed (extends the base domain).                              | `any` | n/a     |   yes    |
| <a name="input_staging_defillama_oracle_template_subdomain"></a> [staging_defillama_oracle_template_subdomain](#input_staging_defillama_oracle_template_subdomain) | The subdomain from which the staging version of the DefiLlama oracle template should be exposed (extends the base domain). | `any` | n/a     |   yes    |
| <a name="input_staging_erc20_kpi_token_template_subdomain"></a> [staging_erc20_kpi_token_template_subdomain](#input_staging_erc20_kpi_token_template_subdomain)    | The subdomain from which the staging version of the ERC20 KPI token template should be exposed (extends the base domain).  | `any` | n/a     |   yes    |
| <a name="input_teaser_subdomain"></a> [teaser_subdomain](#input_teaser_subdomain)                                                                                  | The subdomain from which the teaser page should be exposed (extends the base domain).                                      | `any` | n/a     |   yes    |
| <a name="input_ui_lib_subdomain"></a> [ui_lib_subdomain](#input_ui_lib_subdomain)                                                                                  | The subdomain from which the UI library documentation should be exposed (extends the base domain).                         | `any` | n/a     |   yes    |

## Outputs

| Name                                                                                                     | Description |
| -------------------------------------------------------------------------------------------------------- | ----------- |
| <a name="output_k8s_cluster_certificate"></a> [k8s_cluster_certificate](#output_k8s_cluster_certificate) | n/a         |
| <a name="output_k8s_cluster_endpoint"></a> [k8s_cluster_endpoint](#output_k8s_cluster_endpoint)          | n/a         |
| <a name="output_k8s_cluster_token"></a> [k8s_cluster_token](#output_k8s_cluster_token)                   | n/a         |

<!-- END_TF_DOCS -->
