resource "google_compute_instance" "instance" {
  for_each = var.instances

  project                   = var.project_id
  name                      = each.key
  description               = each.value.description
  zone                      = each.value.zone
  machine_type              = each.value.machine_type
  can_ip_forward            = each.value.can_ip_forward
  deletion_protection       = each.value.deletion_protection
  allow_stopping_for_update = true
  metadata                  = merge({ enable-oslogin = "TRUE" }, each.value.metadata)
  tags                      = each.value.tags
  labels                    = each.value.labels

  boot_disk {
    auto_delete = true

    initialize_params {
      image  = each.value.boot_image
      size   = each.value.boot_disk_size_gb
      type   = each.value.boot_disk_type
      labels = each.value.boot_disk_labels
    }
  }

  network_interface {
    subnetwork = each.value.subnetwork
    network_ip = each.value.internal_ip
    stack_type = each.value.stack_type

    dynamic "access_config" {
      for_each = each.value.enable_external_ip ? [1] : []
      content {
        nat_ip       = each.value.external_ip
        network_tier = each.value.network_tier
      }
    }
  }

  service_account {
    email  = each.value.service_account_email
    scopes = each.value.scopes
  }

  scheduling {
    automatic_restart   = each.value.scheduling.automatic_restart
    on_host_maintenance = each.value.scheduling.on_host_maintenance
    provisioning_model  = each.value.scheduling.provisioning_model
    preemptible         = each.value.scheduling.preemptible
  }

  shielded_instance_config {
    enable_secure_boot          = each.value.secure_boot
    enable_vtpm                 = each.value.enable_vtpm
    enable_integrity_monitoring = each.value.enable_integrity_monitoring
  }
}
