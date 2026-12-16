variable "log_analytics_linked_storage_accounts" {
  description = <<EOT
Map of log_analytics_linked_storage_accounts, attributes below
Required:
    - data_source_type
    - resource_group_name
    - storage_account_ids
    - workspace_id
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    data_source_type    = string
    resource_group_name = string
    storage_account_ids = set(string)
    workspace_id        = string
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_linked_storage_accounts : (
        contains(["Alerts", "AzureWatson", "CustomLogs", "Ingestion", "Query"], v.data_source_type)
      )
    ])
    error_message = "must be one of: \"Alerts\", \"AzureWatson\", \"CustomLogs\", \"Ingestion\", \"Query\""
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_linked_storage_accounts : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_linked_storage_accounts : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_linked_storage_accounts : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_linked_storage_accounts : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_linked_storage_accounts : (
        can(regex("^(/[^/]+/[^/]+)+$", v.workspace_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.log_analytics_linked_storage_accounts : (
        alltrue([for x in v.storage_account_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
}

