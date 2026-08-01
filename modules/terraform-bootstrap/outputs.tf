output "state_bucket" {
  description = "Terraform state bucket attributes."
  value = {
    id       = google_storage_bucket.state.id
    name     = google_storage_bucket.state.name
    location = google_storage_bucket.state.location
    url      = google_storage_bucket.state.url
  }
}

output "plan_service_account" {
  description = "Email of the GitHub Actions planning service account."
  value       = google_service_account.plan.email
}

output "apply_service_account" {
  description = "Email of the GitHub Actions deployment service account."
  value       = google_service_account.apply.email
}

output "plan_workload_identity_provider" {
  description = "Full Workload Identity Provider resource name used by plan workflows."
  value       = google_iam_workload_identity_pool_provider.plan.name
}

output "apply_workload_identity_provider" {
  description = "Full Workload Identity Provider resource name used by apply workflows."
  value       = google_iam_workload_identity_pool_provider.apply.name
}
