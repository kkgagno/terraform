variable "project_id" {
  description = "Google Cloud project in which APIs are enabled."
  type        = string
}

variable "services" {
  description = "Service APIs to enable."
  type        = set(string)
}

variable "disable_on_destroy" {
  description = "Whether Terraform disables APIs when this module is destroyed. Keep false for shared projects."
  type        = bool
  default     = false
}

variable "disable_dependent_services" {
  description = "Whether dependent APIs may also be disabled on destroy."
  type        = bool
  default     = false
}
