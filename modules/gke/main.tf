locals {
  node_pools = merge({}, [
    for cluster_name, cluster in var.clusters : {
      for pool_name, pool in cluster.node_pools : "${cluster_name}/${pool_name}" => merge(pool, {
        cluster_name = cluster_name
        pool_name    = pool_name
      })
    }
  ]...)
}

resource "google_container_cluster" "cluster" {
  for_each = var.clusters

  project             = var.project_id
  name                = each.key
  description         = each.value.description
  location            = each.value.region
  network             = each.value.network
  subnetwork          = each.value.subnetwork
  networking_mode     = "VPC_NATIVE"
  datapath_provider   = each.value.datapath_provider
  deletion_protection = each.value.deletion_protection

  remove_default_node_pool = true
  initial_node_count       = 1

  enable_shielded_nodes = each.value.enable_shielded_nodes

  release_channel {
    channel = each.value.release_channel
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = each.value.pods_secondary_range_name
    services_secondary_range_name = each.value.services_secondary_range_name
  }

  private_cluster_config {
    enable_private_nodes    = each.value.enable_private_nodes
    enable_private_endpoint = each.value.enable_private_endpoint
    master_ipv4_cidr_block  = each.value.master_ipv4_cidr_block

    master_global_access_config {
      enabled = each.value.master_global_access
    }
  }

  dynamic "master_authorized_networks_config" {
    for_each = length(each.value.master_authorized_networks) == 0 ? [] : [each.value.master_authorized_networks]
    content {
      dynamic "cidr_blocks" {
        for_each = master_authorized_networks_config.value
        content {
          cidr_block   = cidr_blocks.value.cidr_block
          display_name = coalesce(cidr_blocks.value.display_name, cidr_blocks.key)
        }
      }
    }
  }

  vertical_pod_autoscaling {
    enabled = each.value.enable_vertical_pod_autoscaling
  }

  logging_config {
    enable_components = ["SYSTEM_COMPONENTS", "WORKLOADS"]
  }

  monitoring_config {
    enable_components = ["SYSTEM_COMPONENTS"]

    managed_prometheus {
      enabled = true
    }
  }

  maintenance_policy {
    daily_maintenance_window {
      start_time = each.value.maintenance_start_time
    }
  }

  resource_labels = each.value.resource_labels
}

resource "google_container_node_pool" "pool" {
  for_each = local.node_pools

  project  = var.project_id
  name     = each.value.pool_name
  location = google_container_cluster.cluster[each.value.cluster_name].location
  cluster  = google_container_cluster.cluster[each.value.cluster_name].name

  autoscaling {
    min_node_count  = each.value.min_node_count
    max_node_count  = each.value.max_node_count
    location_policy = "BALANCED"
  }

  management {
    auto_repair  = each.value.auto_repair
    auto_upgrade = each.value.auto_upgrade
  }

  upgrade_settings {
    max_surge       = each.value.max_surge
    max_unavailable = each.value.max_unavailable
  }

  node_config {
    machine_type    = each.value.machine_type
    image_type      = each.value.image_type
    disk_size_gb    = each.value.disk_size_gb
    disk_type       = each.value.disk_type
    service_account = each.value.service_account_email
    oauth_scopes    = each.value.oauth_scopes
    spot            = each.value.spot
    labels          = each.value.labels
    tags            = each.value.tags

    metadata = {
      disable-legacy-endpoints = "true"
    }

    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }

    dynamic "taint" {
      for_each = each.value.taints
      content {
        key    = taint.value.key
        value  = taint.value.value
        effect = taint.value.effect
      }
    }
  }
}
