# GKE module

Creates one or more regional, private, VPC-native GKE clusters with Workload
Identity, Shielded Nodes, managed Prometheus, Dataplane V2, deletion protection,
and independently autoscaled node pools.

```hcl
module "gke" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/gke?ref=v1.0.0"

  project_id = "example-project"
  clusters = {
    primary = {
      region                        = "us-east1"
      network                       = module.vpc.network.self_link
      subnetwork                    = module.vpc.subnets["app-us-east1"].self_link
      pods_secondary_range_name     = "pods"
      services_secondary_range_name = "services"
      node_pools = {
        general = {
          service_account_email = module.iam.service_accounts["gke-nodes"].email
        }
      }
    }
  }
}
```
