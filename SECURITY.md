# Security

Do not commit credentials, service-account keys, Terraform state, plan files,
or non-example `tfvars` files. GitHub Actions uses short-lived Google Cloud
credentials through Workload Identity Federation.

Report vulnerabilities privately to the repository owner. Do not open a public
issue containing credentials, infrastructure identifiers, or exploit details.
