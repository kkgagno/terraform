# IAM module

Creates service accounts, additive project IAM memberships, and optional custom
roles. It intentionally uses `google_project_iam_member`, avoiding authoritative
policy replacement that could remove bindings owned by other systems.

```hcl
module "iam" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/iam?ref=v1.0.0"

  project_id = "example-project"
  service_accounts = {
    app = {
      display_name  = "Application runtime"
      project_roles = ["roles/logging.logWriter"]
    }
  }
}
```
