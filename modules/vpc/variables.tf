variable "project_id" {
  description = "Google Cloud project where the network is created."
  type        = string
}

variable "name" {
  description = "VPC network name."
  type        = string
}

variable "description" {
  description = "VPC network description."
  type        = string
  default     = "Managed by Terraform"
}

variable "routing_mode" {
  description = "Network-wide dynamic routing mode."
  type        = string
  default     = "GLOBAL"

  validation {
    condition     = contains(["GLOBAL", "REGIONAL"], var.routing_mode)
    error_message = "routing_mode must be GLOBAL or REGIONAL."
  }
}

variable "mtu" {
  description = "Maximum transmission unit in bytes."
  type        = number
  default     = 1460
}

variable "delete_default_routes_on_create" {
  description = "Whether to remove the automatically-created default internet routes."
  type        = bool
  default     = false
}

variable "subnets" {
  description = "Subnets keyed by subnet name. Secondary ranges are keyed by range name."
  type = map(object({
    region                   = string
    ip_cidr_range            = string
    description              = optional(string)
    private_ip_google_access = optional(bool, true)
    purpose                  = optional(string)
    role                     = optional(string)
    stack_type               = optional(string, "IPV4_ONLY")
    ipv6_access_type         = optional(string)
    secondary_ip_ranges      = optional(map(string), {})
    flow_logs = optional(object({
      aggregation_interval = optional(string, "INTERVAL_5_SEC")
      flow_sampling        = optional(number, 0.5)
      metadata             = optional(string, "INCLUDE_ALL_METADATA")
      metadata_fields      = optional(set(string), [])
      filter_expr          = optional(string, "true")
    }))
  }))
  default = {}
}

variable "firewall_rules" {
  description = "Firewall rules keyed by rule name. Exactly one or both of allow and deny may be supplied."
  type = map(object({
    description             = optional(string)
    direction               = optional(string, "INGRESS")
    priority                = optional(number, 1000)
    disabled                = optional(bool, false)
    source_ranges           = optional(set(string))
    destination_ranges      = optional(set(string))
    source_tags             = optional(set(string))
    target_tags             = optional(set(string))
    source_service_accounts = optional(set(string))
    target_service_accounts = optional(set(string))
    allow = optional(list(object({
      protocol = string
      ports    = optional(set(string))
    })), [])
    deny = optional(list(object({
      protocol = string
      ports    = optional(set(string))
    })), [])
    log_metadata = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for rule in values(var.firewall_rules) : length(rule.allow) + length(rule.deny) > 0
    ])
    error_message = "Every firewall rule must contain at least one allow or deny block."
  }
}

variable "nat_gateways" {
  description = "Cloud NAT gateways keyed by NAT name. An empty subnet_names set covers every subnet in the region."
  type = map(object({
    region                              = string
    router_name                         = optional(string)
    router_asn                          = optional(number, 64514)
    subnet_names                        = optional(set(string), [])
    nat_ip_allocate_option              = optional(string, "AUTO_ONLY")
    min_ports_per_vm                    = optional(number)
    max_ports_per_vm                    = optional(number)
    enable_dynamic_port_allocation      = optional(bool, false)
    enable_endpoint_independent_mapping = optional(bool, true)
    log_filter                          = optional(string, "ERRORS_ONLY")
  }))
  default = {}
}

variable "private_service_access" {
  description = "Private services access configuration for services such as Cloud SQL. Set null to disable."
  type = object({
    address_name  = optional(string)
    prefix_length = optional(number, 16)
  })
  default = null
}
