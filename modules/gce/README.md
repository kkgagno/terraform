# Compute Engine module

Creates hardened standalone virtual machines from a typed map. Instances use OS
Login, Shielded VM controls, dedicated service accounts, deletion protection,
and private-only networking by default.

```hcl
module "gce" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/gce?ref=v1.0.0"

  project_id = "example-project"
  instances = {
    utility-01 = {
      zone                  = "us-east1-b"
      subnetwork            = module.vpc.subnets["app-us-east1"].self_link
      service_account_email = module.iam.service_accounts["gce-runtime"].email
      boot_image            = "projects/debian-cloud/global/images/family/debian-12"
    }
  }
}
```
