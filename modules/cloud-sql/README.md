# Cloud SQL module

Creates protected Cloud SQL instances, databases, and optional built-in users.
Private networking, encrypted connections, automated backups, point-in-time
recovery, query insights, and regional availability are the defaults.

```hcl
module "cloud_sql" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/cloud-sql?ref=v1.0.0"

  project_id = "example-project"
  instances = {
    app = {
      region           = "us-east1"
      database_version = "POSTGRES_17"
      tier             = "db-custom-2-7680"
      private_network  = module.vpc.network.self_link
    }
  }
}
```
