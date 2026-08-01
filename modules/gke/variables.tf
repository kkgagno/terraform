variable "project_id" {
  description = "Google Cloud project where GKE clusters are created."
  type        = string
}

variable "clusters" {
  description = "Regional GKE clusters keyed by cluster name. Clusters are private and VPC-native by default."
  type = map(object({
    region                          = string
    network                         = string
    subnetwork                      = string
    pods_secondary_range_name       = string
    services_secondary_range_name   = string
    description                     = optional(string)
    release_channel                 = optional(string, "REGULAR")
    deletion_protection             = optional(bool, true)
    enable_private_nodes            = optional(bool, true)
    enable_private_endpoint         = optional(bool, true)
    master_ipv4_cidr_block          = optional(string, "172.16.0.0/28")
    master_global_access            = optional(bool, false)
    datapath_provider               = optional(string, "ADVANCED_DATAPATH")
    enable_shielded_nodes           = optional(bool, true)
    enable_vertical_pod_autoscaling = optional(bool, true)
    resource_labels                 = optional(map(string), {})
    master_authorized_networks = optional(map(object({
      cidr_block   = string
      display_name = optional(string)
    })), {})
    maintenance_start_time = optional(string, "03:00")
    node_pools = optional(map(object({
      service_account_email = string
      machine_type          = optional(string, "e2-standard-4")
      image_type            = optional(string, "COS_CONTAINERD")
      disk_size_gb          = optional(number, 100)
      disk_type             = optional(string, "pd-balanced")
      min_node_count        = optional(number, 1)
      max_node_count        = optional(number, 3)
      spot                  = optional(bool, false)
      auto_repair           = optional(bool, true)
      auto_upgrade          = optional(bool, true)
      max_surge             = optional(number, 1)
      max_unavailable       = optional(number, 0)
      labels                = optional(map(string), {})
      tags                  = optional(set(string), [])
      oauth_scopes          = optional(set(string), ["https://www.googleapis.com/auth/cloud-platform"])
      taints = optional(list(object({
        key    = string
        value  = string
        effect = string
      })), [])
    })), {})
  }))
  default = {}
}
