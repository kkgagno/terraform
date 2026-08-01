# DEMO: Uncomment this block with project-services.tf. Deletion protection and
# delete_contents_on_destroy are relaxed only to make the demo disposable.

# module "bigquery" {
#   source = "../../../modules/bigquery"
#
#   project_id = local.project_id
#   datasets = {
#     demo_analytics = {
#       location                   = local.region
#       description                = "Disposable analytics demo"
#       delete_contents_on_destroy = true
#       labels = {
#         environment = "demo"
#       }
#     }
#   }
#   tables = {
#     demo_events = {
#       dataset_id          = "demo_analytics"
#       table_id            = "events"
#       deletion_protection = false
#       schema = jsonencode([
#         { name = "event_id", type = "STRING", mode = "REQUIRED" },
#         { name = "event_timestamp", type = "TIMESTAMP", mode = "REQUIRED" },
#       ])
#       time_partitioning = {
#         field = "event_timestamp"
#       }
#     }
#   }
#
#   depends_on = [module.services]
# }
