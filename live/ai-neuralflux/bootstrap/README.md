# ai-neuralflux bootstrap

This root creates the state bucket and GitHub Actions federation resources. The
first run must use local Application Default Credentials because neither the
remote backend nor GitHub federation exists yet.

The active module call lives in `terraform-bootstrap.tf`. Do not comment it out
after bootstrap: removing that call from configuration makes Terraform plan to
destroy the control plane. Use the manual destroy workflow only when intentionally
retiring the entire Terraform setup.

From the repository root on Windows:

```powershell
gcloud auth login
gcloud auth application-default login
gcloud config set project ai-neuralflux
./scripts/bootstrap.ps1
```

The script creates only the protected backend bucket with `gcloud`, initializes
the GCS backend, imports the bucket into Terraform state, and then applies the
remaining bootstrap resources through Terraform. It finishes by printing the
four values to create as GitHub repository Actions variables.
