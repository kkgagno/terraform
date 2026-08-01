# Cloud Run module

Creates Cloud Run v2 services with dedicated runtime identities, bounded
scaling, optional Secret Manager-backed environment variables, direct VPC
egress, explicit invokers, and deletion protection by default.

```hcl
module "cloud_run" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/cloud-run?ref=v1.0.0"

  project_id = "example-project"
  services = {
    api = {
      location              = "us-east1"
      image                 = "us-east1-docker.pkg.dev/example-project/apps/api:1.0.0"
      service_account_email = "api@example-project.iam.gserviceaccount.com"
    }
  }
}
```
