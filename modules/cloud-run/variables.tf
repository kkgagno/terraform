variable "project_id" {
  description = "Google Cloud project where Cloud Run services are created."
  type        = string
}

variable "services" {
  description = "Cloud Run v2 services keyed by service name."
  type = map(object({
    location                         = string
    image                            = string
    service_account_email            = string
    description                      = optional(string)
    ingress                          = optional(string, "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER")
    deletion_protection              = optional(bool, true)
    labels                           = optional(map(string), {})
    annotations                      = optional(map(string), {})
    cpu                              = optional(string, "1")
    memory                           = optional(string, "512Mi")
    cpu_idle                         = optional(bool, true)
    startup_cpu_boost                = optional(bool, false)
    timeout                          = optional(string, "300s")
    max_instance_request_concurrency = optional(number, 80)
    min_instances                    = optional(number, 0)
    max_instances                    = optional(number, 10)
    env                              = optional(map(string), {})
    secret_env = optional(map(object({
      secret  = string
      version = optional(string, "latest")
    })), {})
    invokers = optional(set(string), [])
    vpc_access = optional(object({
      network    = string
      subnetwork = string
      tags       = optional(set(string), [])
      egress     = optional(string, "PRIVATE_RANGES_ONLY")
    }))
  }))
  default = {}
}
