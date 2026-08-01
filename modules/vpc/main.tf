resource "google_compute_network" "network" {
  project                         = var.project_id
  name                            = var.name
  description                     = var.description
  auto_create_subnetworks         = false
  routing_mode                    = var.routing_mode
  mtu                             = var.mtu
  delete_default_routes_on_create = var.delete_default_routes_on_create
}

resource "google_compute_subnetwork" "subnet" {
  for_each = var.subnets

  project                  = var.project_id
  name                     = each.key
  description              = each.value.description
  region                   = each.value.region
  network                  = google_compute_network.network.id
  ip_cidr_range            = each.value.ip_cidr_range
  private_ip_google_access = each.value.private_ip_google_access
  purpose                  = each.value.purpose
  role                     = each.value.role
  stack_type               = each.value.stack_type
  ipv6_access_type         = each.value.ipv6_access_type

  dynamic "secondary_ip_range" {
    for_each = each.value.secondary_ip_ranges
    content {
      range_name    = secondary_ip_range.key
      ip_cidr_range = secondary_ip_range.value
    }
  }

  dynamic "log_config" {
    for_each = each.value.flow_logs == null ? [] : [each.value.flow_logs]
    content {
      aggregation_interval = log_config.value.aggregation_interval
      flow_sampling        = log_config.value.flow_sampling
      metadata             = log_config.value.metadata
      metadata_fields      = log_config.value.metadata_fields
      filter_expr          = log_config.value.filter_expr
    }
  }
}

resource "google_compute_firewall" "rule" {
  for_each = var.firewall_rules

  project                 = var.project_id
  name                    = each.key
  description             = each.value.description
  network                 = google_compute_network.network.name
  direction               = each.value.direction
  priority                = each.value.priority
  disabled                = each.value.disabled
  source_ranges           = each.value.source_ranges
  destination_ranges      = each.value.destination_ranges
  source_tags             = each.value.source_tags
  target_tags             = each.value.target_tags
  source_service_accounts = each.value.source_service_accounts
  target_service_accounts = each.value.target_service_accounts

  dynamic "allow" {
    for_each = each.value.allow
    content {
      protocol = allow.value.protocol
      ports    = allow.value.ports
    }
  }

  dynamic "deny" {
    for_each = each.value.deny
    content {
      protocol = deny.value.protocol
      ports    = deny.value.ports
    }
  }

  dynamic "log_config" {
    for_each = each.value.log_metadata == null ? [] : [each.value.log_metadata]
    content {
      metadata = log_config.value
    }
  }
}

resource "google_compute_router" "nat" {
  for_each = var.nat_gateways

  project = var.project_id
  name    = coalesce(each.value.router_name, "${each.key}-router")
  region  = each.value.region
  network = google_compute_network.network.id

  bgp {
    asn = each.value.router_asn
  }
}

resource "google_compute_router_nat" "nat" {
  for_each = var.nat_gateways

  project                             = var.project_id
  name                                = each.key
  region                              = each.value.region
  router                              = google_compute_router.nat[each.key].name
  nat_ip_allocate_option              = each.value.nat_ip_allocate_option
  source_subnetwork_ip_ranges_to_nat  = length(each.value.subnet_names) == 0 ? "ALL_SUBNETWORKS_ALL_IP_RANGES" : "LIST_OF_SUBNETWORKS"
  min_ports_per_vm                    = each.value.min_ports_per_vm
  max_ports_per_vm                    = each.value.max_ports_per_vm
  enable_dynamic_port_allocation      = each.value.enable_dynamic_port_allocation
  enable_endpoint_independent_mapping = each.value.enable_endpoint_independent_mapping

  dynamic "subnetwork" {
    for_each = each.value.subnet_names
    content {
      name                    = google_compute_subnetwork.subnet[subnetwork.value].id
      source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
    }
  }

  log_config {
    enable = true
    filter = each.value.log_filter
  }
}

resource "google_compute_global_address" "private_services" {
  count = var.private_service_access == null ? 0 : 1

  project       = var.project_id
  name          = coalesce(var.private_service_access.address_name, "${var.name}-private-services")
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = var.private_service_access.prefix_length
  network       = google_compute_network.network.id
}

resource "google_service_networking_connection" "private_services" {
  count = var.private_service_access == null ? 0 : 1

  network                 = google_compute_network.network.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_services[0].name]
}
