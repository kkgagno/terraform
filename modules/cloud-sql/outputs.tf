output "instances" {
  description = "Created Cloud SQL instance attributes keyed by name."
  value = {
    for name, instance in google_sql_database_instance.instance : name => {
      id                            = instance.id
      name                          = instance.name
      connection_name               = instance.connection_name
      private_ip_address            = instance.private_ip_address
      public_ip_address             = instance.public_ip_address
      service_account_email_address = instance.service_account_email_address
    }
  }
}

output "databases" {
  description = "Created database IDs keyed by caller-supplied key."
  value       = { for key, database in google_sql_database.database : key => database.id }
}
