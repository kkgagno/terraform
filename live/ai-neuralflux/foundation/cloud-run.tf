# DEMO: Uncomment this block with project-services.tf and iam.tf. Replace the
# image with an existing Artifact Registry image before applying.

# module "cloud_run" {
#   source = "../../../modules/cloud-run"
#
#   project_id = local.project_id
#   services = {
#     demo-api = {
#       location              = local.region
#       image                 = "us-east1-docker.pkg.dev/ai-neuralflux/apps/demo-api:latest"
#       service_account_email = module.runtime_iam.service_accounts["cloud-run-demo"].email
#       ingress               = "INGRESS_TRAFFIC_ALL"
#       deletion_protection   = false
#       min_instances         = 0
#       max_instances         = 2
#       invokers              = ["allUsers"]
#       env = {
#         ENVIRONMENT = "demo"
#       }
#     }
#   }
#
#   depends_on = [module.services]
# }
