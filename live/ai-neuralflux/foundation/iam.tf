# DEMO: Uncomment this block to create service accounts used by the GCE, GKE,
# and Cloud Run examples. Also uncomment project-services.tf first.

# module "runtime_iam" {
#   source = "../../../modules/iam"
#
#   project_id = local.project_id
#   service_accounts = {
#     gce-demo = {
#       display_name = "GCE demo runtime"
#       project_roles = [
#         "roles/logging.logWriter",
#         "roles/monitoring.metricWriter",
#       ]
#     }
#     gke-demo-nodes = {
#       display_name = "GKE demo node runtime"
#       project_roles = [
#         "roles/artifactregistry.reader",
#         "roles/logging.logWriter",
#         "roles/monitoring.metricWriter",
#         "roles/monitoring.viewer",
#         "roles/stackdriver.resourceMetadata.writer",
#       ]
#     }
#     cloud-run-demo = {
#       display_name = "Cloud Run demo runtime"
#     }
#   }
#
#   depends_on = [module.services]
# }
