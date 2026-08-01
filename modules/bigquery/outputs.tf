output "datasets" {
  description = "Created BigQuery datasets keyed by dataset ID."
  value = {
    for dataset_id, dataset in google_bigquery_dataset.dataset : dataset_id => {
      id         = dataset.id
      dataset_id = dataset.dataset_id
      location   = dataset.location
      self_link  = dataset.self_link
    }
  }
}

output "tables" {
  description = "Created BigQuery table IDs keyed by caller-supplied key."
  value       = { for key, table in google_bigquery_table.table : key => table.id }
}
