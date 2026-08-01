# APIs required by the GCE demo. APIs remain enabled after destroy so shared
# project services are not disrupted.
module "services" {
  source = "../../../modules/project-services"

  project_id = local.project_id
  services = [
    "compute.googleapis.com",
    "iam.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
  ]
}
