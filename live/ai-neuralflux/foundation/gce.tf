# DEMO: Uncomment this block with project-services.tf, iam.tf, and vpc.tf.
# The VM has no external IP and uses IAP-tagged SSH access.

# module "gce" {
#   source = "../../../modules/gce"
#
#   project_id = local.project_id
#   instances = {
#     demo-vm = {
#       zone                  = "us-east1-b"
#       machine_type          = "e2-micro"
#       subnetwork            = module.vpc.subnets["demo-us-east1"].self_link
#       service_account_email = module.runtime_iam.service_accounts["gce-demo"].email
#       boot_image            = "projects/debian-cloud/global/images/family/debian-12"
#       tags                  = ["iap-ssh"]
#       deletion_protection   = false
#     }
#   }
#
#   depends_on = [module.services]
# }
