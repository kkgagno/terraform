# DEMO: Uncomment this block with project-services.tf and vpc.tf. Cloud SQL is
# billable while running. Deletion protection is disabled only for this demo.

# module "cloud_sql" {
#   source = "../../../modules/cloud-sql"
#
#   project_id = local.project_id
#   instances = {
#     demo-postgres = {
#       region              = local.region
#       database_version    = "POSTGRES_17"
#       tier                = "db-custom-1-3840"
#       availability_type   = "ZONAL"
#       disk_size_gb        = 20
#       private_network     = module.vpc.network.self_link
#       allocated_ip_range  = module.vpc.private_service_connection.allocated_range
#       deletion_protection = false
#       user_labels = {
#         environment = "demo"
#       }
#     }
#   }
#   databases = {
#     app = {
#       instance_key = "demo-postgres"
#       name         = "app"
#     }
#   }
#
#   depends_on = [module.services, module.vpc]
# }
