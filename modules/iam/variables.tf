variable "project_id" {
  description = "Google Cloud project where IAM resources are managed."
  type        = string
}

variable "service_accounts" {
  description = "Service accounts keyed by account ID. Project roles are granted additively."
  type = map(object({
    display_name  = optional(string)
    description   = optional(string)
    disabled      = optional(bool, false)
    project_roles = optional(set(string), [])
  }))
  default = {}
}

variable "project_members" {
  description = "Additive project IAM members keyed by role."
  type        = map(set(string))
  default     = {}
}

variable "custom_roles" {
  description = "Project custom roles keyed by role ID."
  type = map(object({
    title       = string
    description = optional(string)
    permissions = set(string)
    stage       = optional(string, "GA")
  }))
  default = {}
}
