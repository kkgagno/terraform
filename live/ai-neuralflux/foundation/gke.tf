# DEMO: Uncomment this block with project-services.tf, iam.tf, and vpc.tf.
# This creates a one-node, private regional GKE demo cluster. Destroy it with
# the manual workflow as soon as the demo is complete to stop cluster/node/NAT
# charges. Deletion protection is disabled only for this disposable example.

# module "gke" {
#   source = "../../../modules/gke"
#
#   project_id = local.project_id
#   clusters = {
#     demo = {
#       region                         = local.region
#       network                        = module.vpc.network.self_link
#       subnetwork                     = module.vpc.subnets["demo-us-east1"].self_link
#       pods_secondary_range_name      = "gke-demo-pods"
#       services_secondary_range_name  = "gke-demo-services"
#       deletion_protection            = false
#       enable_private_nodes           = true
#       enable_private_endpoint        = true
#       master_ipv4_cidr_block         = "172.16.0.0/28"
#       node_pools = {
#         general = {
#           service_account_email = module.runtime_iam.service_accounts["gke-demo-nodes"].email
#           machine_type          = "e2-standard-2"
#           disk_size_gb          = 50
#           min_node_count        = 1
#           max_node_count        = 1
#           spot                  = true
#         }
#       }
#     }
#   }
#
#   depends_on = [module.services]
# }
