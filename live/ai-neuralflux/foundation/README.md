# ai-neuralflux foundation

This root currently defines a minimal private GCE demo using the active module
blocks in `project-services.tf`, `vpc.tf`, `iam.tf`, and `gce.tf`. The remaining
service examples stay commented out.

The current plan creates:

- four required Google Cloud APIs
- one VPC, subnet, and IAP-only SSH firewall rule
- one least-privilege runtime service account
- one private `e2-micro` VM in `us-east1-b`

The VM has no external IP. The VPC intentionally has no Cloud NAT to avoid its
hourly cost, so the VM has Google API access but no general outbound internet.

After the pull request plan is reviewed and merged, manually run **Terraform
apply or destroy**, select `foundation` and `apply`, then type
`apply foundation`. Merging alone never deploys infrastructure.

When the demo is finished, run the same workflow with `foundation`, `destroy`,
and `destroy foundation`.

Everything uncommented in this root shares one state and is destroyed together.
For long-lived or independently owned applications, create a separate live root
and GCS prefix instead of adding it here.
