locals {
  dataset_iam = flatten([
    for binding_key, binding in var.dataset_iam : [
      for member in binding.members : {
        key        = "${binding_key}:${member}"
        dataset_id = binding.dataset_id
        role       = binding.role
        member     = member
      }
    ]
  ])
}

resource "google_bigquery_dataset" "dataset" {
  for_each = var.datasets

  project                         = var.project_id
  dataset_id                      = each.key
  location                        = each.value.location
  friendly_name                   = each.value.friendly_name
  description                     = each.value.description
  delete_contents_on_destroy      = each.value.delete_contents_on_destroy
  default_table_expiration_ms     = each.value.default_table_expiration_ms
  default_partition_expiration_ms = each.value.default_partition_expiration_ms
  max_time_travel_hours           = each.value.max_time_travel_hours
  is_case_insensitive             = each.value.is_case_insensitive
  storage_billing_model           = each.value.storage_billing_model
  labels                          = each.value.labels

  dynamic "default_encryption_configuration" {
    for_each = each.value.kms_key_name == null ? [] : [each.value.kms_key_name]
    content {
      kms_key_name = default_encryption_configuration.value
    }
  }
}

resource "google_bigquery_table" "table" {
  for_each = var.tables

  project                  = var.project_id
  dataset_id               = google_bigquery_dataset.dataset[each.value.dataset_id].dataset_id
  table_id                 = each.value.table_id
  description              = each.value.description
  schema                   = each.value.view == null ? each.value.schema : null
  deletion_protection      = each.value.deletion_protection
  clustering               = each.value.clustering
  expiration_time          = each.value.expiration_time
  labels                   = each.value.labels
  require_partition_filter = each.value.time_partitioning == null ? false : each.value.require_partition_filter

  dynamic "time_partitioning" {
    for_each = each.value.time_partitioning == null ? [] : [each.value.time_partitioning]
    content {
      type          = time_partitioning.value.type
      field         = time_partitioning.value.field
      expiration_ms = time_partitioning.value.expiration_ms
    }
  }

  dynamic "view" {
    for_each = each.value.view == null ? [] : [each.value.view]
    content {
      query          = view.value.query
      use_legacy_sql = view.value.use_legacy_sql
    }
  }
}

resource "google_bigquery_dataset_iam_member" "member" {
  for_each = { for binding in local.dataset_iam : binding.key => binding }

  project    = var.project_id
  dataset_id = google_bigquery_dataset.dataset[each.value.dataset_id].dataset_id
  role       = each.value.role
  member     = each.value.member
}
