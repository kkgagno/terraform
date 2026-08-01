# Minimal disposable VPC for the GCE demo. The subnet provides private Google
# API access, but no Cloud NAT is created, avoiding its hourly charge.
module "vpc" {
  source = "../../../modules/vpc"

  project_id = local.project_id
  name       = "demo-gce-vpc"

  subnets = {
    demo-gce-us-east1 = {
      region        = local.region
      ip_cidr_range = "10.10.0.0/24"
      flow_logs     = {}
    }
  }

  firewall_rules = {
    demo-gce-allow-iap-ssh = {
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

  depends_on = [module.services]
}
