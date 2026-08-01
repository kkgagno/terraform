# Contributing

1. Create a short-lived branch from `main`.
2. Run `terraform fmt -recursive -check`.
3. Run `terraform init -backend=false` and `terraform validate` in each changed
   module or live root.
4. Open a pull request and review the generated plans.
5. Merge only after required checks pass. Apply or destroy an allowlisted root
   only through the manual, approval-gated workflow on protected `main`.

Changes to a module input or output are API changes. Prefer additive changes,
use typed variables, keep secure defaults, and update the module README and
example in the same pull request.
