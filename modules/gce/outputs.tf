output "instances" {
  description = "Created Compute Engine instance attributes keyed by name."
  value = {
    for name, instance in google_compute_instance.instance : name => {
      id           = instance.id
      self_link    = instance.self_link
      zone         = instance.zone
      internal_ip  = instance.network_interface[0].network_ip
      external_ip  = try(instance.network_interface[0].access_config[0].nat_ip, null)
      machine_type = instance.machine_type
    }
  }
}
