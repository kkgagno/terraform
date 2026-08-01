# Terraform bootstrap module

Creates the versioned and protected GCS state bucket, distinct GitHub Actions
plan/apply service accounts, and separate Workload Identity Federation pools.
The apply provider trusts immutable GitHub owner/repository IDs and accepts only
pushes or manual runs from the configured deployment branch.

This module is intended for a one-time locally authenticated bootstrap. After
the bucket exists, migrate its state into the GCS backend and let the protected
apply workflow maintain it.
