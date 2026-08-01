output "project_id" {
  description = "Google Cloud project managed by this root."
  value       = local.project_id
}

output "network" {
  description = "Primary VPC attributes for workload roots."
  value       = module.vpc.network
}

output "subnets" {
  description = "Primary VPC subnets for workload roots."
  value       = module.vpc.subnets
}

output "runtime_service_accounts" {
  description = "Runtime service accounts for workload roots."
  value       = module.runtime_iam.service_accounts
}
