# BigQuery module

Creates datasets, tables, partitioned tables, logical views, encryption
configuration, and additive dataset IAM. Stateful resources resist accidental
deletion by default.

```hcl
module "bigquery" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/bigquery?ref=v1.0.0"

  project_id = "example-project"
  datasets = {
    analytics = { location = "us-east1" }
  }
  tables = {
    events = {
      dataset_id = "analytics"
      table_id   = "events"
      schema     = file("${path.module}/schemas/events.json")
      time_partitioning = { field = "event_timestamp" }
    }
  }
}
```
