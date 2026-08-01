output "enabled_services" {
  description = "Service APIs managed by this module."
  value       = sort(keys(google_project_service.service))
}
