# ACTIVE CONTROL-PLANE CONFIGURATION
#
# Unlike the commented foundation catalog, this block must remain active. It
# manages the existing state bucket, GitHub OIDC pools, CI service accounts, and
# IAM bindings. Commenting it out would plan destruction of those resources.

module "bootstrap" {
  source = "../../../modules/terraform-bootstrap"

  project_id            = "ai-neuralflux"
  state_bucket_name     = "ai-neuralflux-tf-state"
  state_bucket_location = "us-east1"

  github_repository    = "kkgagno/terraform"
  github_repository_id = "1319607985"
  github_owner_id      = "54768852"
  deployment_branch    = "main"

  labels = {
    environment = "shared"
    managed_by  = "terraform"
    owner       = "neuralflux"
  }
}
