# ai-neuralflux foundation

This root enables foundational APIs and creates the shared VPC, Cloud NAT,
private services access, and runtime service accounts. It intentionally does
not create billable GKE, Cloud SQL, Compute Engine, Cloud Run, or BigQuery
workloads until their requirements are known.

Create a separate live root and state prefix for each independent workload.
Consume the reusable modules in `modules/` and the outputs from this state.
