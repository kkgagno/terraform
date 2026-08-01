resource "google_sql_database_instance" "instance" {
  for_each = var.instances

  project             = var.project_id
  name                = each.key
  region              = each.value.region
  database_version    = each.value.database_version
  deletion_protection = each.value.deletion_protection

  settings {
    tier              = each.value.tier
    edition           = each.value.edition
    availability_type = each.value.availability_type
    disk_type         = each.value.disk_type
    disk_size         = each.value.disk_size_gb
    disk_autoresize   = each.value.disk_autoresize
    user_labels       = each.value.user_labels

    ip_configuration {
      ipv4_enabled       = each.value.ipv4_enabled
      private_network    = each.value.private_network
      allocated_ip_range = each.value.allocated_ip_range
      ssl_mode           = each.value.ssl_mode
    }

    backup_configuration {
      enabled                        = each.value.backup.enabled
      start_time                     = each.value.backup.start_time
      point_in_time_recovery_enabled = each.value.backup.point_in_time_recovery_enabled

      backup_retention_settings {
        retained_backups = each.value.backup.retained_backups
        retention_unit   = "COUNT"
      }
    }

    maintenance_window {
      day          = each.value.maintenance.day
      hour         = each.value.maintenance.hour
      update_track = each.value.maintenance.update_track
    }

    insights_config {
      query_insights_enabled  = each.value.insights.query_insights_enabled
      query_string_length     = each.value.insights.query_string_length
      record_application_tags = each.value.insights.record_application_tags
      record_client_address   = each.value.insights.record_client_address
    }

    dynamic "database_flags" {
      for_each = each.value.database_flags
      content {
        name  = database_flags.key
        value = database_flags.value
      }
    }
  }
}

resource "google_sql_database" "database" {
  for_each = var.databases

  project   = var.project_id
  instance  = google_sql_database_instance.instance[each.value.instance_key].name
  name      = each.value.name
  charset   = each.value.charset
  collation = each.value.collation
}

resource "google_sql_user" "user" {
  for_each = nonsensitive(toset(keys(var.users)))

  project  = var.project_id
  instance = google_sql_database_instance.instance[var.users[each.key].instance_key].name
  name     = var.users[each.key].name
  password = var.users[each.key].password
  host     = var.users[each.key].host
  type     = var.users[each.key].type
}
