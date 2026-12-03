variable "batch_accounts" {
  description = <<EOT
Map of batch_accounts, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - allowed_authentication_modes
    - pool_allocation_mode
    - public_network_access_enabled
    - storage_account_authentication_mode
    - storage_account_id
    - storage_account_node_identity
    - tags
    - encryption (block):
        - key_vault_key_id (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - key_vault_reference (block):
        - id (required)
        - url (required)
    - network_profile (block):
        - account_access (optional, block):
            - default_action (optional)
            - ip_rule (optional, block):
                - action (optional)
                - ip_range (required)
        - node_management_access (optional, block):
            - default_action (optional)
            - ip_rule (optional, block):
                - action (optional)
                - ip_range (required)
EOT

  type = map(object({
    location                            = string
    name                                = string
    resource_group_name                 = string
    allowed_authentication_modes        = optional(set(string))
    pool_allocation_mode                = optional(string)
    public_network_access_enabled       = optional(bool)
    storage_account_authentication_mode = optional(string)
    storage_account_id                  = optional(string)
    storage_account_node_identity       = optional(string)
    tags                                = optional(map(string))
    encryption = optional(list(object({
      key_vault_key_id = optional(string)
    })))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    key_vault_reference = optional(object({
      id  = string
      url = string
    }))
    network_profile = optional(object({
      account_access = optional(object({
        default_action = optional(string)
        ip_rule = optional(list(object({
          action   = optional(string)
          ip_range = string
        })))
      }))
      node_management_access = optional(object({
        default_action = optional(string)
        ip_rule = optional(list(object({
          action   = optional(string)
          ip_range = string
        })))
      }))
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        (can(regex("^[a-z0-9]+$", v.name))) && (length(v.name) >= 3 && length(v.name) <= 24)
      )
    ])
    error_message = "all of: lowercase letters and numbers only are allowed; must be between 3 and 24 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.storage_account_authentication_mode == null || (contains(["BatchAccountManagedIdentity", "StorageKeys"], v.storage_account_authentication_mode))
      )
    ])
    error_message = "must be one of: BatchAccountManagedIdentity, StorageKeys"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.allowed_authentication_modes == null || (alltrue([for x in v.allowed_authentication_modes : contains(["AAD", "SharedKey", "TaskAuthenticationToken"], x)]))
      )
    ])
    error_message = "must be one of: AAD, SharedKey, TaskAuthenticationToken"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.pool_allocation_mode == null || (contains(["BatchService", "UserSubscription"], v.pool_allocation_mode))
      )
    ])
    error_message = "must be one of: BatchService, UserSubscription"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.network_profile == null || (v.network_profile.account_access == null || (v.network_profile.account_access.default_action == null || (contains(["Allow", "Deny"], v.network_profile.account_access.default_action))))
      )
    ])
    error_message = "must be one of: Allow, Deny"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.network_profile == null || (v.network_profile.account_access == null || (v.network_profile.account_access.ip_rule == null || alltrue([for item in v.network_profile.account_access.ip_rule : (can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|30))?$", item.ip_range)))])))
      )
    ])
    error_message = "must start with IPV4 address and/or slash, number of bits (0-30) as prefix. Example: 127.0.0.1/8"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.network_profile == null || (v.network_profile.account_access == null || (v.network_profile.account_access.ip_rule == null || alltrue([for item in v.network_profile.account_access.ip_rule : (item.action == null || (contains(["Allow"], item.action)))])))
      )
    ])
    error_message = "must be one of: Allow"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.network_profile == null || (v.network_profile.node_management_access == null || (v.network_profile.node_management_access.default_action == null || (contains(["Allow", "Deny"], v.network_profile.node_management_access.default_action))))
      )
    ])
    error_message = "must be one of: Allow, Deny"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.network_profile == null || (v.network_profile.node_management_access == null || (v.network_profile.node_management_access.ip_rule == null || alltrue([for item in v.network_profile.node_management_access.ip_rule : (can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|30))?$", item.ip_range)))])))
      )
    ])
    error_message = "must start with IPV4 address and/or slash, number of bits (0-30) as prefix. Example: 127.0.0.1/8"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.network_profile == null || (v.network_profile.node_management_access == null || (v.network_profile.node_management_access.ip_rule == null || alltrue([for item in v.network_profile.node_management_access.ip_rule : (item.action == null || (contains(["Allow"], item.action)))])))
      )
    ])
    error_message = "must be one of: Allow"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: UserAssigned, SystemAssigned"
  }
  validation {
    condition = alltrue([
      for k, v in var.batch_accounts : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 15 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

