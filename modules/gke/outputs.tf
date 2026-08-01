output "clusters" {
  description = "Created GKE cluster attributes keyed by cluster name."
  value = {
    for name, cluster in google_container_cluster.cluster : name => {
      id       = cluster.id
      name     = cluster.name
      location = cluster.location
      endpoint = cluster.endpoint
    }
  }
}

output "node_pools" {
  description = "Created GKE node pool IDs keyed by cluster/pool."
  value       = { for key, pool in google_container_node_pool.pool : key => pool.id }
}
