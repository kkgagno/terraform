output "network" {
  description = "Created VPC network attributes."
  value = {
    id        = google_compute_network.network.id
    name      = google_compute_network.network.name
    self_link = google_compute_network.network.self_link
  }
}

output "subnets" {
  description = "Created subnets keyed by name."
  value = {
    for name, subnet in google_compute_subnetwork.subnet : name => {
      id                  = subnet.id
      name                = subnet.name
      region              = subnet.region
      self_link           = subnet.self_link
      ip_cidr_range       = subnet.ip_cidr_range
      secondary_ip_ranges = subnet.secondary_ip_range
    }
  }
}

output "nat_gateways" {
  description = "Created Cloud NAT gateway IDs keyed by name."
  value       = { for name, nat in google_compute_router_nat.nat : name => nat.id }
}

output "private_service_connection" {
  description = "Private services access connection, or null when disabled."
  value = var.private_service_access == null ? null : {
    allocated_range = google_compute_global_address.private_services[0].name
    peering         = google_service_networking_connection.private_services[0].peering
  }
}
