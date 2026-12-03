# terraform-rhcs-rosa-hcp
Terraform module which creates ROSA HCP cluster

## Introduction

This module serves as a comprehensive solution for deploying, configuring and managing Red Hat OpenShift on AWS (ROSA) Hosted Control Plane (HCP) clusters within your AWS environment. With a focus on simplicity and efficiency, this module streamlines the process of setting up and maintaining ROSA HCP clusters, enabling users to use the power of OpenShift on AWS infrastructure effortlessly.

## Example Usage

```
module "hcp" {
  source = "terraform-redhat/rosa-hcp/rhcs"
  version = "1.6.2"

  cluster_name           = "my-cluster"
  openshift_version      = "4.14.24"
  machine_cidr           = "10.0.0.0/16"
  aws_subnet_ids         = ["subnet-1", "subnet-2"]
  aws_availability_zones = ["us-west-2a"]
  replicas               = 2

  // STS configuration
  create_account_roles  = true
  account_role_prefix   = "my-cluster-account"
  create_oidc           = true
  create_operator_roles = true
  operator_role_prefix  = "my-cluster-operator"
}
```

> **Note:** The `version` argument above selects a published release of this module from the Terraform Registry, and that release carries its own `rhcs` provider constraint. The Requirements and Inputs tables further down are generated from the current module source in this repository, not from that release, so the two can list different `rhcs` versions. Here they do: module release `1.6.2` requires `rhcs = 1.6.2` exactly, while the Requirements table further down requires a newer `rhcs` version, so no single provider version satisfies both. Follow one or the other, not both.
>
> Release `1.6.2`, the one pinned above, does not declare `external_auth_provider` or `external_auth_provider_console_client_secret`, so adding either input to the example as written fails with an unsupported argument error. To use these inputs, either pin a module release whose Inputs table on the Terraform Registry lists them (check that table for the release you intend to pin), or consume the current module source from a local checkout: omit the `version` argument and set `source` to a path into your checkout, the way the root-module examples do. See [`examples/rosa-hcp-public/main.tf`](examples/rosa-hcp-public/main.tf), which uses `source = "../../"`.

## Sub-modules

Sub-modules included in this module:

- account-iam-resource: Handles the provisioning of Identity and Access Management (IAM) resources required for managing access and permissions in the AWS account associated with the ROSA HCP cluster.
- additional-cp-sg: Allows the association of an existing Virtual Private Cloud (VPC) Security Group to the Control-Plane PrivateLink Endpoint. Requires ROSA version 4.17.2 or later. 
- external-auth-provider: Manages the [`rhcs_external_auth_provider`](https://registry.terraform.io/providers/terraform-redhat/rhcs/latest/docs/resources/external_auth_provider) resource for a ROSA HCP cluster that was created with external authentication enabled.
- idp: Responsible for configuring Identity Providers (IDPs) within the ROSA HCP cluster, faciliting seamless integration with external authentication system such as Github (GH), GitLab, Google, HTPasswd, LDAP and OpenID Connect (OIDC).
- log-forwarder: Manages [`rhcs_log_forwarder`](https://registry.terraform.io/providers/terraform-redhat/rhcs/latest/docs/resources/log_forwarder) resources to forward cluster logs to Amazon S3 or Amazon CloudWatch.
- image-mirrors: Manages the configuration of image digest mirror sets for ROSA HCP clusters, enabling container image mirroring to redirect image pulls from source registries to mirror registries for zero-egress networking and improved performance.
- machine-pool: Facilitates the management of machine pools within the ROSA HCP cluster, enabling users to scale resources and adjust specifications based on workload demands.
- notification-contacts: Manages [`rhcs_cluster_notification_contacts`](https://registry.terraform.io/providers/terraform-redhat/rhcs/latest/docs/resources/cluster_notification_contacts) resources to configure OCM account usernames that receive cluster notifications for a cluster's subscription.
- oidc-config-and-provider: Manages the configuration of OpenID Connect (OIDC) hosted files and providers for ROSA HCP clusters, enabling secure authentication and access control mechanisms for operator roles.
- operator-roles: Oversees the management of roles assigned to operators within the ROSA HCP cluster, enabling to perform required actions with appropriate permissions on the lifecyle of a cluster.
- rosa-cluster-hcp: Handles the core configuration and provisioning of the ROSA HCP cluster, including cluster networking, security settings and other essential components.
- vpc: Handles the configuration and provisioning of the Virtual Private Cloud (VPC) infrastracture required for hosting the ROSA HCP cluster and it's associated resources.

The primary sub-modules responsible for ROSA HCP cluster creation includes optional configurations for setting up account roles, operator roles and OIDC config/provider. This comprehensive module handles the entire process of provisioning and configuring ROSA HCP clusters in your AWS environment.

## Testing

Contributors are encouraged to add Terraform tests when introducing or substantially changing a submodule, so configuration stays aligned with provider behavior before changes merge.

Before opening a PR, run **`make pre-push-checks`** (or the individual targets below). That flow is the intended single merge gate for OpenShift Prow once `openshift/release` is updated.

- **`make verify`** — For each example: `terraform init` + `validate` at **pinned** provider versions (`examples/**/versions.tf`), then at the **AWS floor** (`examples/**/.aws-provider-floor`). See [`developer-docs/providers-and-versions.md`](developer-docs/providers-and-versions.md).

## Provider compatibility

- **Consumer floor (root):** [`versions.tf`](versions.tf) — minimum to use the root module (`aws >= 6.51.0`).
- **Examples:** exact provider pins in `examples/**/versions.tf` (Renovate-managed for aws/rhcs); AWS floors in `.aws-provider-floor` for CI.
- **Submodule-only** use may work below the root floor when the cluster submodule is not in the graph (for example `ocm-role` at `6.0.0`).
- **Lock files:** not committed (gitignored); CI uses ephemeral locks only.

See [`developer-docs/providers-and-versions.md`](developer-docs/providers-and-versions.md) for submodule floors and Renovate policy.

- **`make lint`** — Runs `terraform fmt -check -recursive` and [tflint](https://github.com/terraform-linters/tflint) across the root module and submodules so formatting and common Terraform issues are caught early.
- **`make unit-tests`** — For each submodule that contains **`modules/<name>/tests/*.tftest.hcl`**, runs `terraform init -backend=false` and `terraform test` from `modules/<name>/` (requires **Terraform 1.6+**). If no matching files exist, the target succeeds without running tests. This is separate from **`make tests`**, which runs the legacy `tests.sh` script.

Place tests under **`modules/<name>/tests/`** (for example `modules/my-module/tests/example.tftest.hcl`). You need the Terraform CLI and tflint on your PATH; `make lint` runs `tflint --init`, which may download plugins from [.tflint.hcl](.tflint.hcl).

## Pre-requisites

* [Terraform CLI](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli) (1.4.6+) must be installed.
* An [AWS account](https://aws.amazon.com/free/?all-free-tier) and the [associated credentials](https://docs.aws.amazon.com/IAM/latest/UserGuide/security-creds.html) that allow you to create resources. These credentials must be configured for the AWS provider (see [Authentication and Configuration](https://registry.terraform.io/providers/hashicorp/aws/latest/docs#authentication-and-configuration) section in AWS terraform provider documentation.)
* The [ROSA getting started AWS prerequisites](https://console.redhat.com/openshift/create/rosa/getstarted) must be completed.
* A valid [OpenShift Cluster Manager API Token](https://console.redhat.com/openshift/token) must be configured (see [Authentication and configuration](https://registry.terraform.io/providers/terraform-redhat/rhcs/latest/docs#authentication-and-configuration) for more information).

We recommend you install the following CLI tools:

* [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
* [ROSA CLI](https://docs.openshift.com/rosa/cli_reference/rosa_cli/rosa-get-started-cli.html)
* [Openshift CLI (oc)](https://docs.openshift.com/rosa/cli_reference/openshift_cli/getting-started-cli.html)

<!-- BEGIN_AUTOMATED_TF_DOCS_BLOCK -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.7 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.51.0 |
| <a name="requirement_null"></a> [null](#requirement\_null) | >= 3.3.0 |
| <a name="requirement_rhcs"></a> [rhcs](#requirement\_rhcs) | >= 1.7.14 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.51.0 |
| <a name="provider_null"></a> [null](#provider\_null) | >= 3.3.0 |
| <a name="provider_rhcs"></a> [rhcs](#provider\_rhcs) | >= 1.7.14 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_account_iam_resources"></a> [account\_iam\_resources](#module\_account\_iam\_resources) | ./modules/account-iam-resources | n/a |
| <a name="module_oidc_config_and_provider"></a> [oidc\_config\_and\_provider](#module\_oidc\_config\_and\_provider) | ./modules/oidc-config-and-provider | n/a |
| <a name="module_operator_roles"></a> [operator\_roles](#module\_operator\_roles) | ./modules/operator-roles | n/a |
| <a name="module_rhcs_hcp_additional_controlplane_sg"></a> [rhcs\_hcp\_additional\_controlplane\_sg](#module\_rhcs\_hcp\_additional\_controlplane\_sg) | ./modules/additional-cp-sg | n/a |
| <a name="module_rhcs_hcp_external_auth_provider"></a> [rhcs\_hcp\_external\_auth\_provider](#module\_rhcs\_hcp\_external\_auth\_provider) | ./modules/external-auth-provider | n/a |
| <a name="module_rhcs_hcp_image_mirrors"></a> [rhcs\_hcp\_image\_mirrors](#module\_rhcs\_hcp\_image\_mirrors) | ./modules/image-mirrors | n/a |
| <a name="module_rhcs_hcp_kubelet_configs"></a> [rhcs\_hcp\_kubelet\_configs](#module\_rhcs\_hcp\_kubelet\_configs) | ./modules/kubelet-configs | n/a |
| <a name="module_rhcs_hcp_log_forwarder"></a> [rhcs\_hcp\_log\_forwarder](#module\_rhcs\_hcp\_log\_forwarder) | ./modules/log-forwarder | n/a |
| <a name="module_rhcs_hcp_machine_pool"></a> [rhcs\_hcp\_machine\_pool](#module\_rhcs\_hcp\_machine\_pool) | ./modules/machine-pool | n/a |
| <a name="module_rhcs_hcp_notification_contacts"></a> [rhcs\_hcp\_notification\_contacts](#module\_rhcs\_hcp\_notification\_contacts) | ./modules/notification-contacts | n/a |
| <a name="module_rhcs_identity_provider"></a> [rhcs\_identity\_provider](#module\_rhcs\_identity\_provider) | ./modules/idp | n/a |
| <a name="module_rosa_cluster_hcp"></a> [rosa\_cluster\_hcp](#module\_rosa\_cluster\_hcp) | ./modules/rosa-cluster-hcp | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [null_resource.validations](https://registry.terraform.io/providers/hashicorp/null/latest/docs/resources/resource) | resource |
| [rhcs_dns_domain.dns_domain](https://registry.terraform.io/providers/terraform-redhat/rhcs/latest/docs/resources/dns_domain) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_account_role_prefix"></a> [account\_role\_prefix](#input\_account\_role\_prefix) | User-defined prefix for all generated AWS resources (default "account-role-<random>") | `string` | `null` | no |
| <a name="input_additional_trust_bundle"></a> [additional\_trust\_bundle](#input\_additional\_trust\_bundle) | A string containing a PEM-encoded X.509 certificate bundle that will be added to the nodes' trusted certificate store. This value is sensitive and is redacted in plan output. | `string` | `null` | no |
| <a name="input_admin_credentials_password"></a> [admin\_credentials\_password](#input\_admin\_credentials\_password) | Admin password that is created with the cluster. The password must contain at least 14 characters (ASCII-standard) without whitespaces including uppercase letters, lowercase letters, and numbers or symbols. | `string` | `null` | no |
| <a name="input_admin_credentials_username"></a> [admin\_credentials\_username](#input\_admin\_credentials\_username) | Admin username that is created with the cluster. auto generated username - "cluster-admin" | `string` | `null` | no |
| <a name="input_audit_log_arn"></a> [audit\_log\_arn](#input\_audit\_log\_arn) | ARN of an existing, user-created IAM role that forwards cluster audit logs to AWS CloudWatch. The role's trust policy must federate the cluster OIDC provider for the service account system:serviceaccount:openshift-config-managed:cloudwatch-audit-exporter. This module does not create the IAM role. The default `null` leaves forwarding disabled on create. To disable forwarding on an already-enabled cluster, set this to explicit `null`. Omitting the variable after it was set falls back to the default `null` and plans removal of the existing ARN (not a remote-preserving no-op). An empty string `""` is passed through unchanged (the module does not normalize it); with RHCS provider 1.7.10 a day-2 `""` change was observed to fail with `Provider produced inconsistent result after apply`, so prefer explicit `null` to disable. Cross-account forwarding is not supported. | `string` | `null` | no |
| <a name="input_auto_node"></a> [auto\_node](#input\_auto\_node) | AutoNode (Karpenter) configuration. Requires OpenShift 4.22 or later. The rhcs provider also requires `wait_for_create_complete = true`. `role_arn` is the IAM role used by the Karpenter controller; it is not created by this module. AutoNode cannot be disabled once enabled. | <pre>object({<br/>    mode     = optional(string, "enabled")<br/>    role_arn = string<br/>  })</pre> | `null` | no |
| <a name="input_autoscaler_max_node_provision_time"></a> [autoscaler\_max\_node\_provision\_time](#input\_autoscaler\_max\_node\_provision\_time) | Maximum time cluster-autoscaler waits for node to be provisioned. | `string` | `null` | no |
| <a name="input_autoscaler_max_nodes_total"></a> [autoscaler\_max\_nodes\_total](#input\_autoscaler\_max\_nodes\_total) | Maximum number of nodes in all node groups. Cluster autoscaler will not grow the cluster beyond this number. | `number` | `null` | no |
| <a name="input_autoscaler_max_pod_grace_period"></a> [autoscaler\_max\_pod\_grace\_period](#input\_autoscaler\_max\_pod\_grace\_period) | Gives pods graceful termination time before scaling down. | `number` | `null` | no |
| <a name="input_autoscaler_pod_priority_threshold"></a> [autoscaler\_pod\_priority\_threshold](#input\_autoscaler\_pod\_priority\_threshold) | To allow users to schedule 'best-effort' pods, which shouldn't trigger Cluster Autoscaler actions, but only run when there are spare resources available. | `number` | `null` | no |
| <a name="input_aws_account_arn"></a> [aws\_account\_arn](#input\_aws\_account\_arn) | AWS account ARN for cluster creator. Use in CI/CD with STS assume-role to avoid drift from dynamic session ARNs. Provide stable role ARN (e.g., arn:aws:iam::123456789012:role/MyRole). If not provided, automatically detected from the currently connected account. If properties.rosa\_creator\_arn is set, it takes precedence over aws\_account\_arn. Remove that property to use aws\_account\_arn. | `string` | `null` | no |
| <a name="input_aws_additional_allowed_principals"></a> [aws\_additional\_allowed\_principals](#input\_aws\_additional\_allowed\_principals) | The additional allowed principals to use when installing the cluster. | `list(string)` | `null` | no |
| <a name="input_aws_additional_compute_security_group_ids"></a> [aws\_additional\_compute\_security\_group\_ids](#input\_aws\_additional\_compute\_security\_group\_ids) | The additional security group IDs to be added to the default worker machine pool. | `list(string)` | `null` | no |
| <a name="input_aws_additional_control_plane_security_group_ids"></a> [aws\_additional\_control\_plane\_security\_group\_ids](#input\_aws\_additional\_control\_plane\_security\_group\_ids) | The additional security group IDs to be added to the control plane VPC endpoint. | `list(string)` | `null` | no |
| <a name="input_aws_availability_zones"></a> [aws\_availability\_zones](#input\_aws\_availability\_zones) | The AWS availability zones where instances of the default worker machine pool are deployed. Leave empty for the installer to pick availability zones | `list(string)` | `[]` | no |
| <a name="input_aws_billing_account_id"></a> [aws\_billing\_account\_id](#input\_aws\_billing\_account\_id) | The AWS billing account identifier where all resources are billed. If no information is provided, the data will be retrieved from the currently connected account. | `string` | `null` | no |
| <a name="input_aws_subnet_ids"></a> [aws\_subnet\_ids](#input\_aws\_subnet\_ids) | The Subnet IDs to use when installing the cluster. | `list(string)` | n/a | yes |
| <a name="input_base_dns_domain"></a> [base\_dns\_domain](#input\_base\_dns\_domain) | Base DNS domain name previously reserved, e.g. '1vo8.p3.openshiftapps.com'. | `string` | `null` | no |
| <a name="input_channel"></a> [channel](#input\_channel) | Y-stream specific channel for the cluster version (e.g., 'stable-4.16'). This parameter specifies the upgrade path for the cluster. Cannot be used together with 'version\_channel\_group'. | `string` | `null` | no |
| <a name="input_cluster_autoscaler_enabled"></a> [cluster\_autoscaler\_enabled](#input\_cluster\_autoscaler\_enabled) | Enable Autoscaler for this cluster. This resource is currently unavailable and using will result in error 'Autoscaler configuration is not available' | `bool` | `false` | no |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Name of the cluster. After the creation of the resource, it is not possible to update the attribute value. | `string` | n/a | yes |
| <a name="input_compute_machine_type"></a> [compute\_machine\_type](#input\_compute\_machine\_type) | Identifies the Instance type used by the default worker machine pool e.g. `m5.xlarge`. Use the `rhcs_machine_types` data source to find the possible values. | `string` | `null` | no |
| <a name="input_create_account_roles"></a> [create\_account\_roles](#input\_create\_account\_roles) | Create the aws account roles for rosa | `bool` | `false` | no |
| <a name="input_create_admin_user"></a> [create\_admin\_user](#input\_create\_admin\_user) | To create cluster admin user with default username `cluster-admin` and generated password. It will be ignored if `admin_credentials_username` or `admin_credentials_password` is set. (default: false) | `bool` | `null` | no |
| <a name="input_create_dns_domain_reservation"></a> [create\_dns\_domain\_reservation](#input\_create\_dns\_domain\_reservation) | Creates reserves a dns domain domain for the cluster. This value will be created by the install step if not pre created via this configuration. | `bool` | `false` | no |
| <a name="input_create_oidc"></a> [create\_oidc](#input\_create\_oidc) | Create the oidc resources. This value should not be updated, please create a new resource instead or use the submodule to create a new oidc config | `bool` | `false` | no |
| <a name="input_create_operator_roles"></a> [create\_operator\_roles](#input\_create\_operator\_roles) | Create the aws account roles for rosa | `bool` | `false` | no |
| <a name="input_default_ingress_component_routes"></a> [default\_ingress\_component\_routes](#input\_default\_ingress\_component\_routes) | Component routes for the default ingress. Only 'console' and 'downloads' keys are supported. The map must not be empty; set hostname and tls\_secret\_ref together for a component, or leave both empty. | <pre>map(object({<br/>    hostname       = optional(string)<br/>    tls_secret_ref = optional(string)<br/>  }))</pre> | `null` | no |
| <a name="input_default_ingress_listening_method"></a> [default\_ingress\_listening\_method](#input\_default\_ingress\_listening\_method) | Listening Method for ingress. Options are ["internal", "external"]. Default is "external". When empty is set based on private variable. | `string` | `""` | no |
| <a name="input_delete_protection"></a> [delete\_protection](#input\_delete\_protection) | When true, prevents cluster deletion via Red Hat OpenShift Cluster Manager (OCM). Set to false and apply before running terraform destroy. | `bool` | `null` | no |
| <a name="input_destroy_timeout"></a> [destroy\_timeout](#input\_destroy\_timeout) | Maximum duration in minutes to allow for destroying resources. (Default: 60 minutes) | `number` | `null` | no |
| <a name="input_disable_waiting_in_destroy"></a> [disable\_waiting\_in\_destroy](#input\_disable\_waiting\_in\_destroy) | Disable addressing cluster state in the destroy resource. Default value is false, and so a `destroy` will wait for the cluster to be deleted. | `bool` | `null` | no |
| <a name="input_domain_prefix"></a> [domain\_prefix](#input\_domain\_prefix) | Creates a domain\_prefix for your ROSA cluster. Defaults to a random string if not set | `string` | `null` | no |
| <a name="input_ec2_metadata_http_tokens"></a> [ec2\_metadata\_http\_tokens](#input\_ec2\_metadata\_http\_tokens) | Determines which EC2 Instance Metadata Service (IMDS) mode the cluster nodes use. Set to `required` for IMDSv2 only, or `optional` for IMDS v1 or v2. When omitted, the OpenShift Cluster Manager API determines the value, which is `required` for new clusters. This value applies only to the initial machine pool created with the cluster. Configure additional machine pools separately. Available since OpenShift 4.11.0. Cannot be changed after creation. | `string` | `null` | no |
| <a name="input_etcd_encryption"></a> [etcd\_encryption](#input\_etcd\_encryption) | Add etcd encryption. By default etcd data is encrypted at rest. This option configures etcd encryption on top of existing storage encryption. | `bool` | `null` | no |
| <a name="input_etcd_kms_key_arn"></a> [etcd\_kms\_key\_arn](#input\_etcd\_kms\_key\_arn) | The key ARN is the Amazon Resource Name (ARN) of a CMK. It is a unique, fully qualified identifier for the CMK. A key ARN includes the AWS account, Region, and the key ID. | `string` | `null` | no |
| <a name="input_external_auth_provider"></a> [external\_auth\_provider](#input\_external\_auth\_provider) | External authentication provider for the cluster. When non-null, creates one rhcs\_external\_auth\_provider resource. When null (default), external authentication providers are not managed. PREREQUISITE: the cluster must be created with external\_auth\_providers\_enabled = true. That attribute cannot be changed after cluster creation, so this variable never enables it. OpenShift Cluster Manager permits one external authentication provider per cluster. Setting this variable forces wait\_for\_create\_complete = true, so the cluster reaches the ready state before the provider is created, even if wait\_for\_create\_complete is set to false. That forcing has one further effect: the module manages the cluster default ingress (rhcs\_hcp\_default\_ingress) only while wait\_for\_create\_complete is true, so a configuration that sets wait\_for\_create\_complete = false brings the default ingress under management while this variable is set. Supply the console client secret through the separate external\_auth\_provider\_console\_client\_secret variable. issuer\_ca takes PEM certificate content, for example file("ca.pem"), not a file path. The root module always creates the provider and does not expose the sub-module create\_external\_auth\_provider flag, so adopt a pre-existing provider by importing it. Relative to this repository's own root configuration the command is: terraform import 'module.rhcs\_hcp\_external\_auth\_provider[0].rhcs\_external\_auth\_provider.this[0]' <cluster\_id>,<name>. When you call this module from your own configuration, prepend your module call path to that address. For a module block named hcp the address becomes 'module.hcp.module.rhcs\_hcp\_external\_auth\_provider[0].rhcs\_external\_auth\_provider.this[0]'. For additional details regarding the variables used, refer to the [external-auth-provider sub-module](./modules/external-auth-provider). Requires terraform-redhat/rhcs provider >= 1.7.13. | <pre>object({<br/>    name                         = string<br/>    issuer_url                   = string<br/>    issuer_audiences             = set(string)<br/>    issuer_ca                    = optional(string)<br/>    claim_mapping_groups_claim   = optional(string)<br/>    claim_mapping_username_claim = optional(string)<br/>    claim_validation_rule        = optional(list(string))<br/>    console_client_id            = optional(string)<br/>    console_extra_scopes         = optional(set(string))<br/>  })</pre> | `null` | no |
| <a name="input_external_auth_provider_console_client_secret"></a> [external\_auth\_provider\_console\_client\_secret](#input\_external\_auth\_provider\_console\_client\_secret) | OIDC client secret for the OpenShift console, used together with external\_auth\_provider.console\_client\_id. Both must be set together. The API never returns this value, so an import leaves it null in state and it must be present in the configuration before updating a confidential console client. Ignored when external\_auth\_provider is null. | `string` | `null` | no |
| <a name="input_external_auth_providers_enabled"></a> [external\_auth\_providers\_enabled](#input\_external\_auth\_providers\_enabled) | Enable external auth providers on the cluster. | `bool` | `null` | no |
| <a name="input_host_prefix"></a> [host\_prefix](#input\_host\_prefix) | Subnet prefix length to assign to each individual node. For example, if host prefix is set to "23", then each node is assigned a /23 subnet out of the given CIDR. | `number` | `null` | no |
| <a name="input_http_proxy"></a> [http\_proxy](#input\_http\_proxy) | A proxy URL to use for creating HTTP connections outside the cluster. The URL scheme must be http. This value is sensitive and is redacted in plan output. | `string` | `null` | no |
| <a name="input_https_proxy"></a> [https\_proxy](#input\_https\_proxy) | A proxy URL to use for creating HTTPS connections outside the cluster. This value is sensitive and is redacted in plan output. | `string` | `null` | no |
| <a name="input_identity_providers"></a> [identity\_providers](#input\_identity\_providers) | Provides a generic approach to add multiple identity providers after the creation of the cluster. This variable allows users to specify configurations for multiple identity providers in a flexible and customizable manner, facilitating the management of resources post-cluster deployment. For additional details regarding the variables used, refer to the [idp sub-module](./modules/idp). For non-primitive variables (such as maps, lists, and objects), supply the JSON-encoded string. | `map(any)` | `{}` | no |
| <a name="input_ignore_machine_pools_deletion_error"></a> [ignore\_machine\_pools\_deletion\_error](#input\_ignore\_machine\_pools\_deletion\_error) | Ignore machine pool deletion error. Assists when cluster resource is managed within the same file for the destroy use case | `bool` | `false` | no |
| <a name="input_image_mirrors"></a> [image\_mirrors](#input\_image\_mirrors) | Provides a generic approach to add multiple image mirrors after the creation of the cluster. This variable allows users to specify configurations for multiple image mirrors in a flexible and customizable manner, facilitating the management of resources post-cluster deployment. For additional details regarding the variables used, refer to the [image-mirrors sub-module](./modules/image-mirrors). For non-primitive variables (such as maps, lists, and objects), supply the JSON-encoded string. | `map(any)` | `{}` | no |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | The key ARN is the Amazon Resource Name (ARN) of a CMK. It is a unique, fully qualified identifier for the CMK. A key ARN includes the AWS account, Region, and the key ID. | `string` | `null` | no |
| <a name="input_kubelet_configs"></a> [kubelet\_configs](#input\_kubelet\_configs) | Provides a generic approach to add multiple kubelet configs after the creation of the cluster. This variable allows users to specify configurations for multiple kubelet configs in a flexible and customizable manner, facilitating the management of resources post-cluster deployment. For additional details regarding the variables used, refer to the [kubelet-configs sub-module](./modules/kubelet-configs). For non-primitive variables (such as maps, lists, and objects), supply the JSON-encoded string. | `map(any)` | `{}` | no |
| <a name="input_log_forwarders"></a> [log\_forwarders](#input\_log\_forwarders) | Provides a typed map to add multiple log forwarders after cluster creation. Each entry maps to one rhcs\_log\_forwarder and must specify exactly one destination (s3 or cloudwatch), plus at least one non-empty applications or groups entry. For additional details, refer to the [log-forwarder sub-module](./modules/log-forwarder). Requires terraform-redhat/rhcs provider version that includes the rhcs\_log\_forwarder resource. | <pre>map(object({<br/>    s3 = optional(object({<br/>      bucket_name   = string<br/>      bucket_prefix = optional(string)<br/>    }))<br/>    cloudwatch = optional(object({<br/>      log_group_name            = string<br/>      log_distribution_role_arn = string<br/>    }))<br/>    applications = optional(list(string))<br/>    groups = optional(list(object({<br/>      id      = string<br/>      version = optional(string)<br/>    })))<br/>  }))</pre> | `{}` | no |
| <a name="input_machine_cidr"></a> [machine\_cidr](#input\_machine\_cidr) | Block of IP addresses used by OpenShift while installing the cluster, for example "10.0.0.0/16". | `string` | `null` | no |
| <a name="input_machine_pools"></a> [machine\_pools](#input\_machine\_pools) | Provides a typed map to add multiple machine pools after cluster creation. Each key is an arbitrary label; each value aligns with the [machine-pool](./modules/machine-pool) submodule (required: name, subnet\_id, openshift\_version, aws\_node\_pool). Optional fields match that module's optional inputs; omit autoscaling to use a fixed replica count with autoscaling disabled. `aws_node_pool.tags` can be updated after creation when the cluster is on OpenShift 4.20.0 or later; a pool tag overrides the cluster tag with the same key. A pool tag with the same key and value as a cluster tag is treated as inherited, not stored as an override, so a later change to that cluster tag, including one made outside Terraform, also changes the pool's value. The next refresh then records the new value for that configured pool key, and applying the resulting plan sets the pool's configured value as an override. To keep inheriting the cluster value, remove the key from the pool's tags. Omit `aws_node_pool.tags` to leave pool-specific tags unmanaged; see the machine-pool submodule for details. | <pre>map(object({<br/>    name              = string<br/>    subnet_id         = string<br/>    openshift_version = string<br/>    aws_node_pool = object({<br/>      instance_type                   = string<br/>      tags                            = optional(map(string))<br/>      additional_security_group_ids   = optional(list(string))<br/>      capacity_reservation_id         = optional(string)<br/>      capacity_reservation_preference = optional(string)<br/>      ec2_metadata_http_tokens        = optional(string)<br/>      node_drain_grace_period         = optional(number)<br/>      use_spot_instances              = optional(bool)<br/>      max_spot_price                  = optional(number)<br/>    })<br/>    autoscaling = optional(object({<br/>      enabled      = bool<br/>      min_replicas = number<br/>      max_replicas = number<br/>    }))<br/>    replicas    = optional(number)<br/>    auto_repair = optional(bool)<br/>    taints = optional(list(object({<br/>      key           = string<br/>      value         = string<br/>      schedule_type = string<br/>    })))<br/>    labels                       = optional(map(string))<br/>    tuning_configs               = optional(list(string))<br/>    upgrade_acknowledgements_for = optional(string)<br/>    kubelet_configs              = optional(string)<br/>    ignore_deletion_error        = optional(bool)<br/>    management = optional(object({<br/>      max_surge       = optional(string)<br/>      max_unavailable = optional(string)<br/>      type            = optional(string)<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_managed_oidc"></a> [managed\_oidc](#input\_managed\_oidc) | OIDC type managed or unmanaged oidc. Only active when create\_oidc also enabled. This value should not be updated, please create a new resource instead | `bool` | `true` | no |
| <a name="input_max_hcp_cluster_wait_timeout_in_minutes"></a> [max\_hcp\_cluster\_wait\_timeout\_in\_minutes](#input\_max\_hcp\_cluster\_wait\_timeout\_in\_minutes) | Maximum duration in minutes to wait for the cluster to become ready. Only applies when wait\_for\_create\_complete is true. When null, the rhcs provider applies its default of 45 minutes. | `number` | `null` | no |
| <a name="input_max_machinepool_wait_timeout_in_minutes"></a> [max\_machinepool\_wait\_timeout\_in\_minutes](#input\_max\_machinepool\_wait\_timeout\_in\_minutes) | Maximum duration in minutes to wait for the initial machine pools to become available. Only applies when wait\_for\_std\_compute\_nodes\_complete is true (which requires wait\_for\_create\_complete = true). When null, the rhcs provider applies its default of 60 minutes. | `number` | `null` | no |
| <a name="input_no_cni"></a> [no\_cni](#input\_no\_cni) | Disable CNI creation to let users bring their own CNI. Set wait\_for\_std\_compute\_nodes\_complete to false when enabled. This value cannot be changed after cluster creation. | `bool` | `false` | no |
| <a name="input_no_proxy"></a> [no\_proxy](#input\_no\_proxy) | A comma-separated list of destination domain names, domains, IP addresses or other network CIDRs to exclude proxying. This value is not sensitive. Terraform still redacts the whole planned proxy object, this value included, whenever any proxy input produces a proxy block, including when you set only no\_proxy. The cluster submodule builds that object with a conditional, and Terraform adds the sensitivity of a conditional's condition to its result, while the condition itself reads the three sensitive proxy variables. | `string` | `null` | no |
| <a name="input_notification_contacts"></a> [notification\_contacts](#input\_notification\_contacts) | Set of OCM account usernames to receive cluster notifications. When non-null, creates an authoritative rhcs\_cluster\_notification\_contacts resource. When null (default), notification contacts are not managed. WARNING: Changing from a non-null value to null destroys the authoritative resource, removing ALL notification contacts from the cluster subscription — including contacts added outside Terraform. Requires terraform-redhat/rhcs provider >= 1.7.10. | `set(string)` | `null` | no |
| <a name="input_oidc_config_id"></a> [oidc\_config\_id](#input\_oidc\_config\_id) | The unique identifier associated with users authenticated through OpenID Connect (OIDC) within the ROSA cluster. If create\_oidc is false this attribute is required. | `string` | `null` | no |
| <a name="input_oidc_endpoint_url"></a> [oidc\_endpoint\_url](#input\_oidc\_endpoint\_url) | Registered OIDC configuration issuer URL, added as the trusted relationship to the operator roles. Valid only when create\_oidc is false. | `string` | `null` | no |
| <a name="input_openshift_version"></a> [openshift\_version](#input\_openshift\_version) | Desired version of OpenShift for the cluster, for example '4.1.0'. If version is greater than the currently running version, an upgrade will be scheduled. | `string` | n/a | yes |
| <a name="input_operator_role_prefix"></a> [operator\_role\_prefix](#input\_operator\_role\_prefix) | User-defined prefix for generated AWS operator policies. Use "account-role-prefix" in case no value provided. | `string` | `null` | no |
| <a name="input_path"></a> [path](#input\_path) | The arn path for the account/operator roles as well as their policies. Must begin and end with '/'. | `string` | `"/"` | no |
| <a name="input_permissions_boundary"></a> [permissions\_boundary](#input\_permissions\_boundary) | The ARN of the policy that is used to set the permissions boundary for the IAM roles in STS clusters. | `string` | `""` | no |
| <a name="input_pod_cidr"></a> [pod\_cidr](#input\_pod\_cidr) | Block of IP addresses from which Pod IP addresses are allocated, for example "10.128.0.0/14". | `string` | `null` | no |
| <a name="input_private"></a> [private](#input\_private) | Restrict master API endpoint and application routes to direct, private connectivity. (default: false) | `bool` | `false` | no |
| <a name="input_properties"></a> [properties](#input\_properties) | User defined properties. | `map(string)` | `null` | no |
| <a name="input_registry_config"></a> [registry\_config](#input\_registry\_config) | Registry configuration for this cluster. | <pre>object({<br/>    additional_trusted_ca = optional(map(string))<br/>    allowed_registries_for_import = optional(<br/>      list(<br/>        object(<br/>          {<br/>            domain_name = optional(string)<br/>            insecure    = optional(bool)<br/>          }<br/>        )<br/>      )<br/>    )<br/>    platform_allowlist_id = optional(string)<br/>    registry_sources = optional(<br/>      object(<br/>        {<br/>          allowed_registries  = optional(list(string))<br/>          blocked_registries  = optional(list(string))<br/>          insecure_registries = optional(list(string))<br/>        }<br/>      )<br/>    )<br/>  })</pre> | `null` | no |
| <a name="input_replicas"></a> [replicas](#input\_replicas) | Number of worker nodes to provision. This attribute is applicable solely when autoscaling is disabled. Single zone clusters need at least 2 nodes, multizone clusters need at least 3 nodes. Hosted clusters require that the number of worker nodes be a multiple of the number of private subnets. (default: 2) | `number` | `null` | no |
| <a name="input_service_cidr"></a> [service\_cidr](#input\_service\_cidr) | Block of IP addresses for services, for example "172.30.0.0/16". | `string` | `null` | no |
| <a name="input_spot_termination_queue_url"></a> [spot\_termination\_queue\_url](#input\_spot\_termination\_queue\_url) | URL of a dedicated Amazon SQS queue in the cluster's AWS region for Enhanced Spot interruption handling. The queue must be tagged red-hat=true, receive EventBridge Spot interruption and rebalance events, and have an SQS policy granting EventBridge and the NodePoolManagement role access. See the [official Terraform Spot procedure](https://docs.redhat.com/en/documentation/red_hat_openshift_service_on_aws/4/html/install_clusters/creating-a-red-hat-openshift-service-on-aws-cluster-with-terraform). | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Apply user defined tags to all cluster resources created in AWS. Tags can be updated after creation when the cluster is on OpenShift 4.20.0 or later; on earlier versions they cannot be changed after the cluster is created. When tags are set, including to an empty map, Terraform manages the complete set of customer tags: tags removed from the configuration, or added outside Terraform, are removed from AWS. When tags are null (the default), existing cluster tags are left unmanaged, except that on OpenShift 4.20.0 or later, changing tags from a non-null map to null removes the previously managed tags from AWS once; after that, cluster tags are left unmanaged. The provider rejects an empty tag value, and a key that starts with `api.openshift.com/`, when it updates tags. Machine pools inherit these tags unless the machine pool overrides the same key. A pool tag with the same key and value as a cluster tag is treated as inherited, not stored as an override, so a later change to that cluster tag, including one made outside Terraform, also changes the pool's value. The next refresh then records the new value for that configured pool key, and applying the resulting plan sets the pool's configured value as an override. To keep inheriting the cluster value, remove the key from the pool's tags. In the root module, these tags are also applied to the account roles, operator roles, and OIDC resources the module creates; the AWS provider updates those resources' tags without the OpenShift 4.20.0 requirement. The null behavior above applies only to cluster tags. The module merges these tags with fixed tags of its own on the account roles, operator roles, and, for unmanaged OIDC, the S3 bucket, secret, and objects; the OIDC provider receives only these tags, so it has no module-set tags when tags is null. | `map(string)` | `null` | no |
| <a name="input_trust_policy_external_id"></a> [trust\_policy\_external\_id](#input\_trust\_policy\_external\_id) | External ID for trust policy condition in account roles | `string` | `null` | no |
| <a name="input_upgrade_acknowledgements_for"></a> [upgrade\_acknowledgements\_for](#input\_upgrade\_acknowledgements\_for) | Indicates acknowledgment of agreements required to upgrade the cluster version between minor versions (e.g. a value of "4.12" indicates acknowledgment of any agreements required to upgrade to OpenShift 4.12.z from 4.11 or before). | `string` | `null` | no |
| <a name="input_version_channel_group"></a> [version\_channel\_group](#input\_version\_channel\_group) | Name of the channel group where you select the OpenShift cluster version, for example 'stable'. For ROSA, only 'stable', 'eus', and 'fast' are supported. Cannot be used together with 'channel'. Starting from RHCS Terraform provider version 1.7.7, this attribute no longer has a default value and is computed by the API. | `string` | `null` | no |
| <a name="input_wait_for_create_complete"></a> [wait\_for\_create\_complete](#input\_wait\_for\_create\_complete) | Wait until the cluster is either in a ready state or in an error state. The waiter has a timeout of 45 minutes. (default: true) | `bool` | `true` | no |
| <a name="input_wait_for_std_compute_nodes_complete"></a> [wait\_for\_std\_compute\_nodes\_complete](#input\_wait\_for\_std\_compute\_nodes\_complete) | Wait until the initial set of machine pools to be available. The waiter has a timeout of 60 minutes. (default: true) | `bool` | `true` | no |
| <a name="input_worker_disk_size"></a> [worker\_disk\_size](#input\_worker\_disk\_size) | Default worker machine pool root disk size in GiB (e.g., 300, 400, 500). Leave null to use platform default. | `number` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_account_role_prefix"></a> [account\_role\_prefix](#output\_account\_role\_prefix) | The prefix used for all generated AWS resources. |
| <a name="output_account_roles_arn"></a> [account\_roles\_arn](#output\_account\_roles\_arn) | A map of Amazon Resource Names (ARNs) associated with the AWS IAM roles created. The key in the map represents the name of an AWS IAM role, while the corresponding value represents the associated Amazon Resource Name (ARN) of that role. |
| <a name="output_cluster_admin_password"></a> [cluster\_admin\_password](#output\_cluster\_admin\_password) | The password of the admin user. |
| <a name="output_cluster_admin_username"></a> [cluster\_admin\_username](#output\_cluster\_admin\_username) | The username of the admin user. |
| <a name="output_cluster_api_url"></a> [cluster\_api\_url](#output\_cluster\_api\_url) | The URL of the API server. |
| <a name="output_cluster_channel"></a> [cluster\_channel](#output\_cluster\_channel) | The Y-stream channel for the cluster version, for example 'stable-4.16'. |
| <a name="output_cluster_console_url"></a> [cluster\_console\_url](#output\_cluster\_console\_url) | The URL of the console. |
| <a name="output_cluster_current_version"></a> [cluster\_current\_version](#output\_cluster\_current\_version) | The currently running version of OpenShift on the cluster, for example '4.11.0'. |
| <a name="output_cluster_domain"></a> [cluster\_domain](#output\_cluster\_domain) | The DNS domain of cluster. |
| <a name="output_cluster_id"></a> [cluster\_id](#output\_cluster\_id) | Unique identifier of the cluster. |
| <a name="output_cluster_state"></a> [cluster\_state](#output\_cluster\_state) | The state of the cluster. |
| <a name="output_image_mirror_ids"></a> [image\_mirror\_ids](#output\_image\_mirror\_ids) | A map of image mirror names to their unique identifiers. |
| <a name="output_oidc_config_id"></a> [oidc\_config\_id](#output\_oidc\_config\_id) | The unique identifier associated with users authenticated through OpenID Connect (OIDC) generated by this OIDC config. |
| <a name="output_oidc_endpoint_url"></a> [oidc\_endpoint\_url](#output\_oidc\_endpoint\_url) | Registered OIDC configuration issuer URL, generated by this OIDC config. |
| <a name="output_operator_role_prefix"></a> [operator\_role\_prefix](#output\_operator\_role\_prefix) | Prefix used for generated AWS operator policies. |
| <a name="output_operator_roles_arn"></a> [operator\_roles\_arn](#output\_operator\_roles\_arn) | List of Amazon Resource Names (ARNs) for all operator roles created. |
| <a name="output_path"></a> [path](#output\_path) | The arn path for the account/operator roles as well as their policies. |
| <a name="output_trust_policy_external_id"></a> [trust\_policy\_external\_id](#output\_trust\_policy\_external\_id) | External ID for trust policy condition in account roles |
<!-- END_AUTOMATED_TF_DOCS_BLOCK -->
