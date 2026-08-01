# Dedicated least-privilege service account for the GCE demo.
module "runtime_iam" {
  source = "../../../modules/iam"

  project_id = local.project_id
  service_accounts = {
    demo-gce = {
      display_name = "Demo GCE runtime"
      project_roles = [
        "roles/logging.logWriter",
        "roles/monitoring.metricWriter",
      ]
    }
  }

  depends_on = [module.services]
}
