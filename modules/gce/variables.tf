variable "project_id" {
  description = "Google Cloud project where instances are created."
  type        = string
}

variable "instances" {
  description = "Compute Engine instances keyed by instance name. External IPs are disabled unless explicitly enabled."
  type = map(object({
    zone                        = string
    subnetwork                  = string
    service_account_email       = string
    boot_image                  = string
    machine_type                = optional(string, "e2-micro")
    description                 = optional(string)
    boot_disk_size_gb           = optional(number, 20)
    boot_disk_type              = optional(string, "pd-balanced")
    boot_disk_labels            = optional(map(string), {})
    enable_external_ip          = optional(bool, false)
    external_ip                 = optional(string)
    network_tier                = optional(string, "PREMIUM")
    internal_ip                 = optional(string)
    stack_type                  = optional(string, "IPV4_ONLY")
    scopes                      = optional(set(string), ["https://www.googleapis.com/auth/cloud-platform"])
    metadata                    = optional(map(string), {})
    tags                        = optional(set(string), [])
    labels                      = optional(map(string), {})
    can_ip_forward              = optional(bool, false)
    deletion_protection         = optional(bool, true)
    secure_boot                 = optional(bool, true)
    enable_vtpm                 = optional(bool, true)
    enable_integrity_monitoring = optional(bool, true)
    scheduling = optional(object({
      automatic_restart   = optional(bool, true)
      on_host_maintenance = optional(string, "MIGRATE")
      provisioning_model  = optional(string, "STANDARD")
      preemptible         = optional(bool, false)
    }), {})
  }))
  default = {}
}
