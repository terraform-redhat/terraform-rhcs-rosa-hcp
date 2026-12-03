# Copyright Red Hat
# SPDX-License-Identifier: Apache-2.0

variable "cluster_name" {
  type        = string
  description = "Name of the cluster. After the creation of the resource, it is not possible to update the attribute value."
}

variable "aws_region" {
  type        = string
  default     = null
  description = "The full name of the AWS region used for the ROSA cluster installation, for example 'us-east-1'. If no information is provided, the data will be retrieved from the currently connected account."
}

variable "path" {
  type        = string
  default     = "/"
  description = "The arn path for the account/operator roles as well as their policies. Must begin and end with '/'."
}

variable "trust_policy_external_id" {
  type        = string
  default     = null
  description = "External ID for trust policy condition in account roles"
}

variable "openshift_version" {
  type        = string
  description = "Desired version of OpenShift for the cluster, for example '4.1.0'. If version is greater than the currently running version, an upgrade will be scheduled."
}

variable "version_channel_group" {
  type        = string
  default     = null
  description = "Name of the channel group where you select the OpenShift cluster version, for example 'stable'. For ROSA, only 'stable', 'eus', and 'fast' are supported. Cannot be used together with 'channel'. Starting from RHCS Terraform provider version 1.7.7, this attribute no longer has a default value and is computed by the API."
}

variable "channel" {
  type        = string
  default     = null
  description = "Y-stream specific channel for the cluster version (e.g., 'stable-4.16'). This parameter specifies the upgrade path for the cluster. Cannot be used together with 'version_channel_group'."

  # Mirrors the provider's own validator for rhcs_cluster_rosa_hcp.channel
  # (^(stable|fast|candidate|eus)-\d+\.\d+$), so the accepted prefixes are
  # deliberately wider than the channel groups that version_channel_group
  # documents for ROSA. channel_group itself has no client-side validator: the
  # API decides which groups it supports.
  validation {
    condition     = var.channel == null || can(regex("^(stable|fast|candidate|eus)-\\d+\\.\\d+$", var.channel))
    error_message = "The 'channel' parameter must follow the format '<channel_group>-<version>' (e.g., 'stable-4.16')"
  }
}

variable "aws_account_id" {
  type        = string
  default     = null
  description = "The AWS account identifier where all resources are created during the installation of the ROSA cluster. If no information is provided, the data will be retrieved from the currently connected account."
}

variable "aws_billing_account_id" {
  type        = string
  default     = null
  description = "The AWS billing account identifier where all resources are billed. If no information is provided, the data will be retrieved from the currently connected account."
}

variable "aws_account_arn" {
  type        = string
  default     = null
  description = "AWS account ARN for cluster creator. Use in CI/CD with STS assume-role to avoid drift from dynamic session ARNs. Provide stable role ARN (e.g., arn:aws:iam::123456789012:role/MyRole). If not provided, automatically detected from the currently connected account. If properties.rosa_creator_arn is set, it takes precedence over aws_account_arn. Remove that property to use aws_account_arn."
}

variable "oidc_config_id" {
  type        = string
  description = "The unique identifier associated with users authenticated through OpenID Connect (OIDC) within the ROSA cluster."
}

variable "installer_role_arn" {
  type        = string
  default     = null
  description = "The Amazon Resource Name (ARN) associated with the AWS IAM role used by the ROSA installer."
}

variable "support_role_arn" {
  type        = string
  default     = null
  description = "The Amazon Resource Name (ARN) associated with the AWS IAM role used by Red Hat SREs to enable access to the cluster account in order to provide support."
}

variable "worker_role_arn" {
  type        = string
  default     = null
  description = "The Amazon Resource Name (ARN) associated with the AWS IAM role that will be used by the cluster's compute instances."
}

variable "account_role_prefix" {
  type        = string
  default     = null
  description = "User-defined prefix for all generated AWS resources (default \"account-role-<random>\")"
}
variable "operator_role_prefix" {
  type        = string
  description = "A designated prefix used for the creation of AWS IAM roles asso:willciated with operators within the ROSA environment."
}

variable "aws_subnet_ids" {
  type        = list(string)
  nullable    = false
  description = "The Subnet IDs to use when installing the cluster."
}

variable "kms_key_arn" {
  type        = string
  default     = null
  description = "The key ARN is the Amazon Resource Name (ARN) of a CMK. It is a unique, fully qualified identifier for the CMK. A key ARN includes the AWS account, Region, and the key ID."
}

variable "etcd_kms_key_arn" {
  type        = string
  default     = null
  description = "The key ARN is the Amazon Resource Name (ARN) of a CMK. It is a unique, fully qualified identifier for the CMK. A key ARN includes the AWS account, Region, and the key ID."
}

variable "private" {
  type        = bool
  default     = false
  nullable    = false
  description = "Restrict master API endpoint and application routes to direct, private connectivity. (default: false)"
}

variable "machine_cidr" {
  type        = string
  default     = null
  description = "Block of IP addresses used by OpenShift while installing the cluster, for example \"10.0.0.0/16\"."
}

variable "service_cidr" {
  type        = string
  default     = null
  description = "Block of IP addresses for services, for example \"172.30.0.0/16\"."
}

variable "pod_cidr" {
  type        = string
  default     = null
  description = "Block of IP addresses from which Pod IP addresses are allocated, for example \"10.128.0.0/14\"."
}

variable "host_prefix" {
  type        = number
  default     = null
  description = "Subnet prefix length to assign to each individual node. For example, if host prefix is set to \"23\", then each node is assigned a /23 subnet out of the given CIDR."
}

variable "create_admin_user" {
  type        = bool
  default     = null
  description = "To create cluster admin user with default username `cluster-admin` and generated password. It will be ignored if `admin_credentials_username` or `admin_credentials_password` is set. (default: false)"
}

variable "admin_credentials_username" {
  type        = string
  default     = null
  description = "Admin username that is created with the cluster. auto generated username - \"cluster-admin\""
}

variable "admin_credentials_password" {
  type        = string
  default     = null
  description = "Admin password that is created with the cluster. The password must contain at least 14 characters (ASCII-standard) without whitespaces including uppercase letters, lowercase letters, and numbers or symbols."
  sensitive   = true
}

variable "ec2_metadata_http_tokens" {
  type        = string
  default     = null
  description = "Determines which EC2 Instance Metadata Service (IMDS) mode the cluster nodes use. Set to `required` for IMDSv2 only, or `optional` for IMDS v1 or v2. When omitted, the OpenShift Cluster Manager API determines the value, which is `required` for new clusters. This value applies only to the initial machine pool created with the cluster. Configure additional machine pools separately. Available since OpenShift 4.11.0. Cannot be changed after creation."

  validation {
    condition     = var.ec2_metadata_http_tokens == null ? true : contains(["required", "optional"], var.ec2_metadata_http_tokens)
    error_message = "ec2_metadata_http_tokens must be one of: required, optional."
  }
}

variable "domain_prefix" {
  type        = string
  default     = null
  description = "Creates a domain_prefix for your ROSA cluster. Defaults to a random string if not set"
}

variable "base_dns_domain" {
  type        = string
  default     = null
  description = "Base DNS domain name previously reserved, e.g. '1vo8.p3.openshiftapps.com'."
}

variable "shared_vpc" {
  type = object({
    ingress_private_hosted_zone_id                = string
    internal_communication_private_hosted_zone_id = string
    route53_role_arn                              = string
    vpce_role_arn                                 = string
  })
  default     = null
  description = "Shared VPC settings"
}

variable "aws_additional_allowed_principals" {
  type        = list(string)
  default     = null
  description = "The additional allowed principals to use when installing the cluster."
}

##############################################################
# Proxy variables
#
# http_proxy, https_proxy and additional_trust_bundle mirror the three proxy
# attributes that the rhcs_cluster_rosa_hcp resource schema marks sensitive at
# terraform-redhat/rhcs 1.7.13 (see that resource on the Terraform Registry).
# no_proxy is deliberately left plain, matching the provider, which marks the
# individual proxy attributes rather than the whole block. Even so, Terraform
# redacts the whole planned proxy object, no_proxy included, whenever any of
# the four inputs produces a proxy block, including when only no_proxy is set.
# The cause is the conditional in main.tf: Terraform adds the sensitivity of
# a conditional's condition to its result, and that condition
# reads the three sensitive variables, which keep their sensitivity mark even
# while null. The object members do not mark the object. No output, count,
# for_each or map key in this repository consumes the proxy inputs, so nothing
# else changes.
##############################################################

variable "http_proxy" {
  type        = string
  default     = null
  description = "A proxy URL to use for creating HTTP connections outside the cluster. The URL scheme must be http. This value is sensitive and is redacted in plan output."
  sensitive   = true
}

variable "https_proxy" {
  type        = string
  default     = null
  description = "A proxy URL to use for creating HTTPS connections outside the cluster. This value is sensitive and is redacted in plan output."
  sensitive   = true
}

variable "no_proxy" {
  type        = string
  default     = null
  description = "A comma-separated list of destination domain names, domains, IP addresses or other network CIDRs to exclude proxying. This value is not sensitive. Terraform still redacts the whole planned proxy object, this value included, whenever any proxy input produces a proxy block, including when you set only no_proxy. main.tf builds that object with a conditional, and Terraform adds the sensitivity of a conditional's condition to its result, while the condition itself reads the three sensitive proxy variables."
}

variable "additional_trust_bundle" {
  type        = string
  default     = null
  description = "A string containing a PEM-encoded X.509 certificate bundle that will be added to the nodes' trusted certificate store. This value is sensitive and is redacted in plan output."
  sensitive   = true
}

##############################################################
# Optional properties and tags
##############################################################

variable "properties" {
  description = "User defined properties."
  type        = map(string)
  default     = null
}

variable "tags" {
  description = "Apply user defined tags to all cluster resources created in AWS. Tags can be updated after creation when the cluster is on OpenShift 4.20.0 or later; on earlier versions they cannot be changed after the cluster is created. When tags are set, including to an empty map, Terraform manages the complete set of customer tags: tags removed from the configuration, or added outside Terraform, are removed from AWS. When tags are null (the default), existing cluster tags are left unmanaged, except that on OpenShift 4.20.0 or later, changing tags from a non-null map to null removes the previously managed tags from AWS once; after that, cluster tags are left unmanaged. The provider rejects an empty tag value, and a key that starts with `api.openshift.com/`, when it updates tags. Machine pools inherit these tags unless the machine pool overrides the same key. A pool tag with the same key and value as a cluster tag is treated as inherited, not stored as an override, so a later change to that cluster tag, including one made outside Terraform, also changes the pool's value. The next refresh then records the new value for that configured pool key, and applying the resulting plan sets the pool's configured value as an override. To keep inheriting the cluster value, remove the key from the pool's tags."
  type        = map(string)
  default     = null
}

##############################################################
# Optional ROSA Cluster Installation flags
##############################################################

variable "wait_for_create_complete" {
  type        = bool
  default     = true
  description = "Wait until the cluster is either in a ready state or in an error state. The waiter has a timeout of 45 minutes. (default: true)"
}

variable "wait_for_std_compute_nodes_complete" {
  type        = bool
  default     = true
  description = "Wait until the cluster standard compute nodes are available. The waiter has a timeout of 60 minutes. (default: true)"
}

variable "max_hcp_cluster_wait_timeout_in_minutes" {
  type        = number
  nullable    = true
  default     = null
  description = "Maximum duration in minutes to wait for the cluster to become ready. Only applies when wait_for_create_complete is true. When null, the rhcs provider applies its default of 45 minutes."
}

variable "max_machinepool_wait_timeout_in_minutes" {
  type        = number
  nullable    = true
  default     = null
  description = "Maximum duration in minutes to wait for the initial machine pools to become available. Only applies when wait_for_std_compute_nodes_complete is true (which requires wait_for_create_complete = true). When null, the rhcs provider applies its default of 60 minutes."
}

variable "etcd_encryption" {
  type        = bool
  default     = null
  description = "Add etcd encryption. By default etcd data is encrypted at rest. This option configures etcd encryption on top of existing storage encryption."
}

variable "disable_waiting_in_destroy" {
  type        = bool
  default     = null
  description = "Disable addressing cluster state in the destroy resource. Default value is false, and so a `destroy` will wait for the cluster to be deleted."
}

variable "destroy_timeout" {
  type        = number
  default     = null
  description = "Maximum duration in minutes to allow for destroying resources. (Default: 60 minutes)"
}

variable "upgrade_acknowledgements_for" {
  type        = string
  default     = null
  description = "Indicates acknowledgment of agreements required to upgrade the cluster version between minor versions (e.g. a value of \"4.12\" indicates acknowledgment of any agreements required to upgrade to OpenShift 4.12.z from 4.11 or before)."
}

variable "external_auth_providers_enabled" {
  type        = bool
  default     = null
  description = "Enable external auth providers on the cluster."
}

variable "delete_protection" {
  type        = bool
  default     = null
  description = "When true, prevents cluster deletion via Red Hat OpenShift Cluster Manager (OCM). Set to false and apply before running terraform destroy."
}

variable "no_cni" {
  type        = bool
  default     = false
  description = "Disable CNI creation to let users bring their own CNI. Set wait_for_std_compute_nodes_complete to false when enabled. This value cannot be changed after cluster creation."
}

variable "spot_termination_queue_url" {
  type        = string
  default     = null
  description = "URL of a dedicated Amazon SQS queue in the cluster's AWS region for Enhanced Spot interruption handling. The queue must be tagged red-hat=true, receive EventBridge Spot interruption and rebalance events, and have an SQS policy granting EventBridge and the NodePoolManagement role access. See the [official Terraform Spot procedure](https://docs.redhat.com/en/documentation/red_hat_openshift_service_on_aws/4/html/install_clusters/creating-a-red-hat-openshift-service-on-aws-cluster-with-terraform)."
}

variable "audit_log_arn" {
  type        = string
  nullable    = true
  default     = null
  description = "ARN of an existing, user-created IAM role that forwards cluster audit logs to AWS CloudWatch. The role's trust policy must federate the cluster OIDC provider for the service account system:serviceaccount:openshift-config-managed:cloudwatch-audit-exporter. This module does not create the IAM role. The default `null` leaves forwarding disabled on create. To disable forwarding on an already-enabled cluster, set this to explicit `null`. Omitting the variable after it was set falls back to the default `null` and plans removal of the existing ARN (not a remote-preserving no-op). An empty string `\"\"` is passed through unchanged (the module does not normalize it); with RHCS provider 1.7.10 a day-2 `\"\"` change was observed to fail with `Provider produced inconsistent result after apply`, so prefer explicit `null` to disable. Cross-account forwarding is not supported."
}

##############################################################
# Default Machine Pool Variables
# These attributes are specifically applies for the default Machine Pool and becomes irrelevant once the resource is created.
# Any modifications to the default Machine Pool should be made through the Terraform imported Machine Pool resource.
##############################################################

variable "replicas" {
  type        = number
  default     = null
  description = "Number of worker nodes to provision. This attribute is applicable solely when autoscaling is disabled. Single zone clusters need at least 2 nodes, multizone clusters need at least 3 nodes. Hosted clusters require that the number of worker nodes be a multiple of the number of private subnets. (default: 2)"
}

variable "compute_machine_type" {
  type        = string
  default     = null
  description = "Identifies the Instance type used by the default worker machine pool e.g. `m5.xlarge`. Use the `rhcs_machine_types` data source to find the possible values."
}
variable "aws_availability_zones" {
  type        = list(string)
  default     = []
  description = "The AWS availability zones where instances of the default worker machine pool are deployed. Leave empty for the installer to pick availability zones"
}

variable "worker_disk_size" {
  type        = number
  default     = null
  description = "Worker node root disk size in GiB."

  validation {
    condition = var.worker_disk_size == null ? true : (
      var.worker_disk_size > 0 &&
      floor(var.worker_disk_size) == var.worker_disk_size
    )
    error_message = "worker_disk_size must be a positive whole number (GiB)."
  }
}

variable "aws_additional_compute_security_group_ids" {
  type        = list(string)
  default     = null
  description = "The additional security group IDs to be added to the default worker machine pool."
}

##############################################################
# Autoscaler resource variables
##############################################################

variable "cluster_autoscaler_enabled" {
  type        = bool
  default     = false
  description = "Enable Autoscaler for this cluster. This resource is currently unavailable and using will result in error 'Autoscaler configuration is not available'"
}

variable "autoscaler_max_pod_grace_period" {
  type        = number
  default     = null
  description = "Gives pods graceful termination time before scaling down."
}

variable "autoscaler_pod_priority_threshold" {
  type        = number
  default     = null
  description = "To allow users to schedule 'best-effort' pods, which shouldn't trigger Cluster Autoscaler actions, but only run when there are spare resources available."
}

variable "autoscaler_max_node_provision_time" {
  type        = string
  default     = null
  description = "Maximum time cluster-autoscaler waits for node to be provisioned."
}

variable "autoscaler_max_nodes_total" {
  type        = number
  default     = null
  description = "Maximum number of nodes in all node groups. Cluster autoscaler will not grow the cluster beyond this number."
}

##############################################################
# default_ingress resource variables
##############################################################
variable "default_ingress_listening_method" {
  type        = string
  default     = ""
  description = "Listening Method for ingress. Options are [\"internal\", \"external\"]. Default is \"external\". When empty is set based on private variable."
}

variable "default_ingress_component_routes" {
  type = map(object({
    hostname       = optional(string)
    tls_secret_ref = optional(string)
  }))
  default     = null
  description = "Component routes for the default ingress. Only 'console' and 'downloads' keys are supported. The map must not be empty; set hostname and tls_secret_ref together for a component, or leave both empty."
}

##############################################################
# Registry Configuration
##############################################################
variable "registry_config" {
  type = object({
    additional_trusted_ca = optional(map(string))
    allowed_registries_for_import = optional(
      list(
        object(
          {
            domain_name = optional(string)
            insecure    = optional(bool)
          }
        )
      )
    )
    platform_allowlist_id = optional(string)
    registry_sources = optional(
      object(
        {
          allowed_registries  = optional(list(string))
          blocked_registries  = optional(list(string))
          insecure_registries = optional(list(string))
        }
      )
    )
  })
  default     = null
  description = "Registry configuration for this cluster."

  validation {
    condition = var.registry_config == null ? true : (
      var.registry_config.registry_sources == null ? true : (
        !(
          can(var.registry_config.registry_sources.allowed_registries) &&
          length(coalesce(var.registry_config.registry_sources.allowed_registries, [])) > 0 &&
          can(var.registry_config.registry_sources.blocked_registries) &&
          length(coalesce(var.registry_config.registry_sources.blocked_registries, [])) > 0
        )
      )
    )
    error_message = "Registry config cannot specify both allowed_registries and blocked_registries - they are mutually exclusive."
  }
}

variable "auto_node" {
  type = object({
    mode     = optional(string, "enabled")
    role_arn = string
  })
  default     = null
  description = "AutoNode (Karpenter) configuration. Requires OpenShift 4.22 or later. The rhcs provider also requires `wait_for_create_complete = true`. `role_arn` is the IAM role used by the Karpenter controller. AutoNode cannot be disabled once enabled: keep the block configured."
}
