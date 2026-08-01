# DEMO: Uncomment this block to enable the APIs used by the other examples.
# APIs remain enabled after destroy to avoid disrupting shared project services.

# module "services" {
#   source = "../../../modules/project-services"
#
#   project_id = local.project_id
#   services = [
#     "artifactregistry.googleapis.com",
#     "bigquery.googleapis.com",
#     "compute.googleapis.com",
#     "container.googleapis.com",
#     "iam.googleapis.com",
#     "iamcredentials.googleapis.com",
#     "logging.googleapis.com",
#     "monitoring.googleapis.com",
#     "run.googleapis.com",
#     "secretmanager.googleapis.com",
#     "servicenetworking.googleapis.com",
#     "sqladmin.googleapis.com",
#   ]
# }
