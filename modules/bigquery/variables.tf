variable "project_id" {
  description = "Google Cloud project where BigQuery resources are created."
  type        = string
}

variable "datasets" {
  description = "BigQuery datasets keyed by dataset ID."
  type = map(object({
    location                        = string
    friendly_name                   = optional(string)
    description                     = optional(string)
    delete_contents_on_destroy      = optional(bool, false)
    default_table_expiration_ms     = optional(number)
    default_partition_expiration_ms = optional(number)
    max_time_travel_hours           = optional(number, 168)
    is_case_insensitive             = optional(bool, false)
    storage_billing_model           = optional(string, "LOGICAL")
    kms_key_name                    = optional(string)
    labels                          = optional(map(string), {})
  }))
  default = {}
}

variable "tables" {
  description = "BigQuery tables or logical views keyed by an arbitrary stable key. schema is a JSON string."
  type = map(object({
    dataset_id               = string
    table_id                 = string
    description              = optional(string)
    schema                   = optional(string)
    deletion_protection      = optional(bool, true)
    clustering               = optional(list(string), [])
    expiration_time          = optional(number)
    labels                   = optional(map(string), {})
    require_partition_filter = optional(bool, true)
    time_partitioning = optional(object({
      type          = optional(string, "DAY")
      field         = optional(string)
      expiration_ms = optional(number)
    }))
    view = optional(object({
      query          = string
      use_legacy_sql = optional(bool, false)
    }))
  }))
  default = {}
}

variable "dataset_iam" {
  description = "Additive dataset IAM grants keyed by an arbitrary stable key."
  type = map(object({
    dataset_id = string
    role       = string
    members    = set(string)
  }))
  default = {}
}
