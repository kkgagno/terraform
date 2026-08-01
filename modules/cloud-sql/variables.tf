variable "project_id" {
  description = "Google Cloud project where Cloud SQL resources are created."
  type        = string
}

variable "instances" {
  description = "Cloud SQL instances keyed by instance name. Private IP and deletion protection are the defaults."
  type = map(object({
    region              = string
    database_version    = string
    tier                = string
    private_network     = optional(string)
    allocated_ip_range  = optional(string)
    ipv4_enabled        = optional(bool, false)
    ssl_mode            = optional(string, "ENCRYPTED_ONLY")
    edition             = optional(string, "ENTERPRISE")
    availability_type   = optional(string, "REGIONAL")
    disk_type           = optional(string, "PD_SSD")
    disk_size_gb        = optional(number, 20)
    disk_autoresize     = optional(bool, true)
    deletion_protection = optional(bool, true)
    user_labels         = optional(map(string), {})
    database_flags      = optional(map(string), {})
    backup = optional(object({
      enabled                        = optional(bool, true)
      start_time                     = optional(string, "03:00")
      point_in_time_recovery_enabled = optional(bool, true)
      retained_backups               = optional(number, 14)
    }), {})
    maintenance = optional(object({
      day          = optional(number, 7)
      hour         = optional(number, 4)
      update_track = optional(string, "stable")
    }), {})
    insights = optional(object({
      query_insights_enabled  = optional(bool, true)
      query_string_length     = optional(number, 1024)
      record_application_tags = optional(bool, true)
      record_client_address   = optional(bool, false)
    }), {})
  }))
  default = {}

  validation {
    condition     = alltrue([for instance in values(var.instances) : instance.ipv4_enabled || instance.private_network != null])
    error_message = "Each Cloud SQL instance must enable IPv4 or provide a private_network."
  }
}

variable "databases" {
  description = "Databases keyed by an arbitrary stable key."
  type = map(object({
    instance_key = string
    name         = string
    charset      = optional(string)
    collation    = optional(string)
  }))
  default = {}
}

variable "users" {
  description = "Built-in database users keyed by an arbitrary stable key. Passwords remain in Terraform state; source them from a secret input and never commit them."
  type = map(object({
    instance_key = string
    name         = string
    password     = string
    host         = optional(string)
    type         = optional(string, "BUILT_IN")
  }))
  default   = {}
  sensitive = true
}
