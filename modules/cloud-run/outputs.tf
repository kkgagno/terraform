output "services" {
  description = "Created Cloud Run services keyed by name."
  value = {
    for name, service in google_cloud_run_v2_service.service : name => {
      id       = service.id
      location = service.location
      name     = service.name
      uri      = service.uri
    }
  }
}
