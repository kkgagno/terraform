locals {
  invoker_bindings = flatten([
    for service_name, service in var.services : [
      for member in service.invokers : {
        key          = "${service_name}:${member}"
        service_name = service_name
        member       = member
      }
    ]
  ])
}

resource "google_cloud_run_v2_service" "service" {
  for_each = var.services

  project             = var.project_id
  name                = each.key
  location            = each.value.location
  description         = each.value.description
  ingress             = each.value.ingress
  deletion_protection = each.value.deletion_protection
  labels              = each.value.labels

  template {
    service_account                  = each.value.service_account_email
    timeout                          = each.value.timeout
    max_instance_request_concurrency = each.value.max_instance_request_concurrency
    annotations                      = each.value.annotations

    scaling {
      min_instance_count = each.value.min_instances
      max_instance_count = each.value.max_instances
    }

    containers {
      image = each.value.image

      resources {
        limits = {
          cpu    = each.value.cpu
          memory = each.value.memory
        }
        cpu_idle          = each.value.cpu_idle
        startup_cpu_boost = each.value.startup_cpu_boost
      }

      dynamic "env" {
        for_each = each.value.env
        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = each.value.secret_env
        content {
          name = env.key
          value_source {
            secret_key_ref {
              secret  = env.value.secret
              version = env.value.version
            }
          }
        }
      }
    }

    dynamic "vpc_access" {
      for_each = each.value.vpc_access == null ? [] : [each.value.vpc_access]
      content {
        egress = vpc_access.value.egress
        network_interfaces {
          network    = vpc_access.value.network
          subnetwork = vpc_access.value.subnetwork
          tags       = vpc_access.value.tags
        }
      }
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }
}

resource "google_cloud_run_v2_service_iam_member" "invoker" {
  for_each = { for binding in local.invoker_bindings : binding.key => binding }

  project  = var.project_id
  location = google_cloud_run_v2_service.service[each.value.service_name].location
  name     = google_cloud_run_v2_service.service[each.value.service_name].name
  role     = "roles/run.invoker"
  member   = each.value.member
}
