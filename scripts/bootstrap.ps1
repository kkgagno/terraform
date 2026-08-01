[CmdletBinding()]
param(
  [string]$Terraform = "terraform"
)

$ErrorActionPreference = "Stop"
$root = Resolve-Path (Join-Path $PSScriptRoot "..\live\ai-neuralflux\bootstrap")

if (-not (Get-Command $Terraform -ErrorAction SilentlyContinue)) {
  throw "Terraform was not found. Install Terraform 1.15.x or pass -Terraform with its full path."
}

gcloud auth application-default print-access-token *> $null
if ($LASTEXITCODE -ne 0) {
  throw "Application Default Credentials are unavailable. Run 'gcloud auth application-default login'."
}

Write-Host "Initializing the bootstrap root with temporary local state..."
& $Terraform "-chdir=$root" init -backend=false -input=false
if ($LASTEXITCODE -ne 0) { throw "Terraform initialization failed." }

Write-Host "Review and approve creation of the state bucket and GitHub federation resources."
& $Terraform "-chdir=$root" apply
if ($LASTEXITCODE -ne 0) { throw "Terraform bootstrap apply failed." }

Write-Host "Migrating bootstrap state into the new GCS backend..."
& $Terraform "-chdir=$root" init -migrate-state -force-copy -input=false
if ($LASTEXITCODE -ne 0) {
  throw "State migration failed. Preserve terraform.tfstate and do not rerun apply until migration is repaired."
}

Write-Host "Create GitHub Actions repository variables with these values:"
& $Terraform "-chdir=$root" output
