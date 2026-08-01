output "state_bucket_name" {
  description = "GCS bucket used by every ai-neuralflux Terraform root."
  value       = module.bootstrap.state_bucket.name
}

output "github_actions_plan_service_account" {
  description = "Set this as the GCP_PLAN_SERVICE_ACCOUNT GitHub Actions variable."
  value       = module.bootstrap.plan_service_account
}

output "github_actions_apply_service_account" {
  description = "Set this as the GCP_APPLY_SERVICE_ACCOUNT GitHub Actions variable."
  value       = module.bootstrap.apply_service_account
}

output "github_actions_plan_provider" {
  description = "Set this as the GCP_PLAN_WORKLOAD_IDENTITY_PROVIDER GitHub Actions variable."
  value       = module.bootstrap.plan_workload_identity_provider
}

output "github_actions_apply_provider" {
  description = "Set this as the GCP_APPLY_WORKLOAD_IDENTITY_PROVIDER GitHub Actions variable."
  value       = module.bootstrap.apply_workload_identity_provider
}
