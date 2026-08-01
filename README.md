# NeuralFlux Google Cloud Terraform

Reusable, opinionated Terraform modules and state-isolated live configuration
for Google Cloud. The initial live project is `ai-neuralflux` in `us-east1`.

## Design

```text
GitHub pull request  --OIDC--> tf-plan  --read-only--> GCP
Manual main workflow --OIDC--> tf-apply --apply/destroy--> GCP
                                                     |
                                                     +--> versioned GCS state + locking
```

- Reusable modules contain no provider configuration and can be called from any
  Google Cloud project.
- Live roots are small and use separate GCS prefixes, reducing blast radius and
  keeping state operations fast.
- APIs and IAM grants are additive. Modules do not replace whole project IAM
  policies.
- Private networking, deletion protection, Shielded VM/GKE controls, encrypted
  service connections, backups, and bounded autoscaling are secure defaults.
- GitHub uses short-lived OIDC credentials. No service-account key is required.
- The planning and deployment identities use separate Workload Identity pools.
  Apply trust is restricted to immutable GitHub repository/owner IDs and `main`.

## Module catalog

| Module | Purpose | Important defaults |
|---|---|---|
| `project-services` | Enable project APIs | APIs remain enabled on destroy |
| `iam` | Service accounts, additive IAM, custom roles | No authoritative policy replacement |
| `vpc` | VPC, subnets, firewall, NAT, private services access | Custom-mode network, flow-log support |
| `gce` | Standalone Compute Engine instances | Private IP, OS Login, Shielded VM, deletion protection |
| `gke` | Regional clusters and node pools | Private endpoint/nodes, Workload Identity, Dataplane V2 |
| `cloud-run` | Cloud Run v2 services | Internal/LB ingress, bounded scaling, deletion protection |
| `bigquery` | Datasets, tables, views, IAM | Table deletion protection |
| `cloud-sql` | Instances, databases, users | Private IP, regional HA, PITR, encrypted connections |
| `terraform-bootstrap` | State bucket and GitHub federation | Versioning, soft delete, public-access prevention |

## Reusing a module

Tag releases and pin callers to a tag. The double slash selects a module inside
this repository.

```hcl
module "vpc" {
  source = "git::https://github.com/kkgagno/terraform.git//modules/vpc?ref=v1.0.0"

  project_id = "another-project"
  name       = "primary"
  subnets = {
    primary-us-east1 = {
      region        = "us-east1"
      ip_cidr_range = "10.10.0.0/20"
      flow_logs     = {}
    }
  }
}
```

Each module README contains a focused example. Required inputs have no defaults;
optional inputs use organization-friendly defaults.

## First bootstrap

The state bucket and GitHub trust cannot create themselves through GitHub. An
authorized project administrator performs this one-time local step. The script
pre-creates only the protected bucket with `gcloud`, immediately imports it into
Terraform, and manages every subsequent change through Terraform:

```powershell
gcloud auth login
gcloud auth application-default login
gcloud config set project ai-neuralflux
./scripts/bootstrap.ps1
```

Pass the local Terraform executable when it is not on `PATH`:

```powershell
./scripts/bootstrap.ps1 -Terraform C:\path\to\terraform.exe
```

After migration, create these GitHub repository Actions variables using the
matching Terraform outputs:

| GitHub variable | Bootstrap output |
|---|---|
| `GCP_PLAN_WORKLOAD_IDENTITY_PROVIDER` | `github_actions_plan_provider` |
| `GCP_PLAN_SERVICE_ACCOUNT` | `github_actions_plan_service_account` |
| `GCP_APPLY_WORKLOAD_IDENTITY_PROVIDER` | `github_actions_apply_provider` |
| `GCP_APPLY_SERVICE_ACCOUNT` | `github_actions_apply_service_account` |

Create a GitHub Environment named `production`, require approval for it, and
protect `main` with pull requests plus the Terraform validation and plan checks.
No apply runs on merge. Use the manual **Terraform apply or destroy** workflow,
select one allowlisted root and operation, then enter the exact confirmation
phrase shown by the workflow input.

The `foundation` root is a commented catalog and manages zero resources by
default. Uncomment only the module demo files and dependencies you want.

## Adding workloads

Create a new directory under `live/ai-neuralflux/<workload>` with its own GCS
prefix. Call only the modules the workload needs and consume shared network and
identity outputs from the appropriate state. Add the new root to the PR plan
matrix and to the manual workflow's explicit root allowlist in the same pull
request.

Do not put unrelated applications or more than a few dozen resources in one
state. Do not use CLI workspaces for environment isolation; create explicit
`dev`, `stage`, and `prod` roots and prefixes when additional environments are
introduced.

## Local checks

```powershell
terraform fmt -check -recursive
terraform -chdir=modules/vpc init -backend=false
terraform -chdir=modules/vpc validate
```

Root `.terraform.lock.hcl` files are committed. Module lock files are ignored
because final provider selection belongs to the calling root.
