[CmdletBinding()]
param(
  [string]$Terraform = "terraform"
)

$ErrorActionPreference = "Stop"
$root = Resolve-Path (Join-Path $PSScriptRoot "..\live\ai-neuralflux\bootstrap")
$bucketName = "ai-neuralflux-tf-state"
$bucketUri = "gs://$bucketName"

if (-not (Get-Command $Terraform -ErrorAction SilentlyContinue)) {
  throw "Terraform was not found. Install Terraform 1.15.x or pass -Terraform with its full path."
}

gcloud auth application-default print-access-token *> $null
if ($LASTEXITCODE -ne 0) {
  throw "Application Default Credentials are unavailable. Run 'gcloud auth application-default login'."
}

gcloud storage buckets describe $bucketUri *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host "Creating the protected GCS backend bucket..."
  gcloud storage buckets create $bucketUri `
    --project=ai-neuralflux `
    --location=us-east1 `
    --uniform-bucket-level-access `
    --public-access-prevention `
    --soft-delete-duration=7d
  if ($LASTEXITCODE -ne 0) { throw "State bucket creation failed." }

  gcloud storage buckets update $bucketUri --versioning
  if ($LASTEXITCODE -ne 0) { throw "State bucket versioning failed." }
}

Write-Host "Initializing the GCS backend..."
& $Terraform "-chdir=$root" init -reconfigure -input=false
if ($LASTEXITCODE -ne 0) { throw "Terraform backend initialization failed." }

$stateResources = & $Terraform "-chdir=$root" state list
if ($stateResources -notcontains "module.bootstrap.google_storage_bucket.state") {
  Write-Host "Importing the bootstrap-created bucket into Terraform state..."
  & $Terraform "-chdir=$root" import module.bootstrap.google_storage_bucket.state $bucketName
  if ($LASTEXITCODE -ne 0) { throw "State bucket import failed." }
}

Write-Host "Review and approve creation of the state bucket and GitHub federation resources."
& $Terraform "-chdir=$root" apply
if ($LASTEXITCODE -ne 0) { throw "Terraform bootstrap apply failed." }

Write-Host "Create GitHub Actions repository variables with these values:"
& $Terraform "-chdir=$root" output
