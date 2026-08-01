# DEMO: Uncomment this block for a disposable VPC shared by the examples.
# Cloud NAT has an hourly cost. Remove nat_gateways for public-node demos that
# do not require private egress.

# module "vpc" {
#   source = "../../../modules/vpc"
#
#   project_id = local.project_id
#   name       = "demo"
#
#   subnets = {
#     demo-us-east1 = {
#       region        = local.region
#       ip_cidr_range = "10.10.0.0/20"
#       secondary_ip_ranges = {
#         gke-demo-pods     = "10.20.0.0/16"
#         gke-demo-services = "10.30.0.0/20"
#       }
#       flow_logs = {}
#     }
#   }
#
#   firewall_rules = {
#     allow-iap-ssh = {
#       description   = "Allow SSH only through Identity-Aware Proxy."
#       source_ranges = ["35.235.240.0/20"]
#       target_tags   = ["iap-ssh"]
#       allow = [{
#         protocol = "tcp"
#         ports    = ["22"]
#       }]
#       log_metadata = "INCLUDE_ALL_METADATA"
#     }
#   }
#
#   nat_gateways = {
#     demo-us-east1 = {
#       region = local.region
#     }
#   }
#
#   private_service_access = {
#     prefix_length = 16
#   }
#
#   depends_on = [module.services]
# }
