# Project services module

Enables a caller-supplied set of Google Cloud APIs without disabling shared
services during routine teardown.

```hcl
module "services" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/project-services?ref=v1.0.0"

  project_id = "example-project"
  services = [
    "compute.googleapis.com",
    "container.googleapis.com",
  ]
}
```
