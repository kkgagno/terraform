locals {
  project_id = "ai-neuralflux"
  region     = "us-east1"
}

module "services" {
  source = "../../../modules/project-services"

  project_id = local.project_id
  services = [
    "artifactregistry.googleapis.com",
    "bigquery.googleapis.com",
    "compute.googleapis.com",
    "container.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "run.googleapis.com",
    "secretmanager.googleapis.com",
    "servicenetworking.googleapis.com",
    "sqladmin.googleapis.com",
  ]
}

module "runtime_iam" {
  source = "../../../modules/iam"

  project_id = local.project_id
  service_accounts = {
    gce-runtime = {
      display_name = "Compute Engine runtime"
      project_roles = [
        "roles/logging.logWriter",
        "roles/monitoring.metricWriter",
      ]
    }
    gke-nodes = {
      display_name = "GKE node runtime"
      project_roles = [
        "roles/artifactregistry.reader",
        "roles/logging.logWriter",
        "roles/monitoring.metricWriter",
        "roles/monitoring.viewer",
        "roles/stackdriver.resourceMetadata.writer",
      ]
    }
    cloud-run-runtime = {
      display_name = "Cloud Run application runtime"
    }
  }

  depends_on = [module.services]
}

module "vpc" {
  source = "../../../modules/vpc"

  project_id = local.project_id
  name       = "primary"

  subnets = {
    primary-us-east1 = {
      region        = local.region
      ip_cidr_range = "10.10.0.0/20"
      secondary_ip_ranges = {
        gke-pods     = "10.20.0.0/16"
        gke-services = "10.30.0.0/20"
      }
      flow_logs = {}
    }
  }

  firewall_rules = {
    allow-iap-ssh = {
      description   = "Allow SSH only through Identity-Aware Proxy."
      source_ranges = ["35.235.240.0/20"]
      target_tags   = ["iap-ssh"]
      allow = [{
        protocol = "tcp"
        ports    = ["22"]
      }]
      log_metadata = "INCLUDE_ALL_METADATA"
    }
  }

  nat_gateways = {
    nat-us-east1 = {
      region = local.region
    }
  }

  private_service_access = {
    prefix_length = 16
  }

  depends_on = [module.services]
}
