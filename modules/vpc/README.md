# VPC module

Creates a custom-mode VPC with typed subnets, secondary ranges, VPC Flow Logs,
firewall rules, regional Cloud NAT gateways, and optional private services
access. External access and broad firewall rules are never created implicitly.

```hcl
module "vpc" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/vpc?ref=v1.0.0"

  project_id = "example-project"
  name       = "primary"

  subnets = {
    app-us-east1 = {
      region        = "us-east1"
      ip_cidr_range = "10.10.0.0/20"
      secondary_ip_ranges = {
        pods     = "10.20.0.0/16"
        services = "10.30.0.0/20"
      }
      flow_logs = {}
    }
  }

  nat_gateways = {
    nat-us-east1 = { region = "us-east1" }
  }

  private_service_access = {}
}
```
