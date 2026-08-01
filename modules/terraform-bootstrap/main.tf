locals {
  required_services = toset([
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "serviceusage.googleapis.com",
    "storage.googleapis.com",
    "sts.googleapis.com",
  ])

  github_attribute_mapping = {
    "google.subject"                = "assertion.sub"
    "attribute.event_name"          = "assertion.event_name"
    "attribute.ref"                 = "assertion.ref"
    "attribute.repository"          = "assertion.repository"
    "attribute.repository_id"       = "assertion.repository_id"
    "attribute.repository_owner_id" = "assertion.repository_owner_id"
  }
}

resource "google_project_service" "required" {
  for_each = local.required_services

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_storage_bucket" "state" {
  project                     = var.project_id
  name                        = var.state_bucket_name
  location                    = var.state_bucket_location
  force_destroy               = false
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  labels                      = merge(var.labels, { purpose = "terraform-state" })

  versioning {
    enabled = true
  }

  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [google_project_service.required]
}

resource "google_service_account" "plan" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-plan"
  display_name = "Terraform plan (GitHub Actions)"
  description  = "Read-only project planning identity federated from GitHub Actions."

  depends_on = [google_project_service.required]
}

resource "google_service_account" "apply" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-apply"
  display_name = "Terraform apply (GitHub Actions)"
  description  = "Protected-branch deployment identity federated from GitHub Actions."

  depends_on = [google_project_service.required]
}

resource "google_project_iam_member" "plan" {
  for_each = var.plan_project_roles

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.plan.email}"
}

resource "google_project_iam_member" "apply" {
  for_each = var.apply_project_roles

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.apply.email}"
}

resource "google_project_iam_custom_role" "plan_state_metadata" {
  project     = var.project_id
  role_id     = "${replace(var.name_prefix, "-", "_")}_state_metadata_viewer"
  title       = "Terraform state metadata viewer"
  description = "Allows Terraform plan jobs to refresh state bucket metadata and IAM without changing either."
  permissions = [
    "storage.buckets.get",
    "storage.buckets.getIamPolicy",
  ]
  stage = "GA"
}

resource "google_storage_bucket_iam_member" "plan_state" {
  bucket = google_storage_bucket.state.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.plan.email}"
}

resource "google_storage_bucket_iam_member" "plan_state_metadata" {
  bucket = google_storage_bucket.state.name
  role   = google_project_iam_custom_role.plan_state_metadata.name
  member = "serviceAccount:${google_service_account.plan.email}"
}

resource "google_storage_bucket_iam_member" "apply_state" {
  bucket = google_storage_bucket.state.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.apply.email}"
}

resource "google_iam_workload_identity_pool" "plan" {
  project                   = var.project_id
  workload_identity_pool_id = "${var.name_prefix}-github-plan"
  display_name              = "GitHub Terraform plan"
  description               = "Trust boundary for repository-scoped Terraform plans."

  depends_on = [google_project_service.required]
}

resource "google_iam_workload_identity_pool_provider" "plan" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.plan.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  display_name                       = "${var.github_repository} plans"
  attribute_mapping                  = local.github_attribute_mapping
  attribute_condition                = "assertion.repository_id == '${var.github_repository_id}' && assertion.repository_owner_id == '${var.github_owner_id}'"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_iam_workload_identity_pool" "apply" {
  project                   = var.project_id
  workload_identity_pool_id = "${var.name_prefix}-github-apply"
  display_name              = "GitHub Terraform apply"
  description               = "Trust boundary restricted to protected-branch Terraform applies."

  depends_on = [google_project_service.required]
}

resource "google_iam_workload_identity_pool_provider" "apply" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.apply.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  display_name                       = "${var.github_repository} applies"
  attribute_mapping                  = local.github_attribute_mapping
  attribute_condition                = "assertion.repository_id == '${var.github_repository_id}' && assertion.repository_owner_id == '${var.github_owner_id}' && assertion.ref == 'refs/heads/${var.deployment_branch}' && (assertion.event_name == 'push' || assertion.event_name == 'workflow_dispatch')"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "plan_federation" {
  service_account_id = google_service_account.plan.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.plan.name}/attribute.repository_id/${var.github_repository_id}"
}

resource "google_service_account_iam_member" "apply_federation" {
  service_account_id = google_service_account.apply.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.apply.name}/attribute.repository_id/${var.github_repository_id}"
}
