variable "project_id" {
  description = "Google Cloud project that hosts Terraform state and deployment identities."
  type        = string
}

variable "state_bucket_name" {
  description = "Globally unique Cloud Storage bucket name for Terraform state."
  type        = string
}

variable "state_bucket_location" {
  description = "Cloud Storage location for Terraform state."
  type        = string
  default     = "us-east1"
}

variable "github_repository" {
  description = "GitHub repository in owner/name form. Used for readable identity attributes."
  type        = string
}

variable "github_repository_id" {
  description = "Immutable numeric GitHub repository ID trusted by Workload Identity Federation."
  type        = string
}

variable "github_owner_id" {
  description = "Immutable numeric GitHub repository-owner ID trusted by Workload Identity Federation."
  type        = string
}

variable "deployment_branch" {
  description = "Only this branch can exchange an OIDC token through the apply provider."
  type        = string
  default     = "main"
}

variable "name_prefix" {
  description = "Short prefix for Terraform service accounts and identity pools."
  type        = string
  default     = "tf"
}

variable "plan_project_roles" {
  description = "Project roles granted to the pull-request planning identity."
  type        = set(string)
  default     = ["roles/viewer"]
}

variable "apply_project_roles" {
  description = "Project roles granted to the protected-branch deployment identity. Tighten this set as resource ownership is split across projects."
  type        = set(string)
  default = [
    "roles/artifactregistry.admin",
    "roles/bigquery.admin",
    "roles/cloudsql.admin",
    "roles/compute.admin",
    "roles/container.admin",
    "roles/iam.serviceAccountAdmin",
    "roles/iam.serviceAccountUser",
    "roles/iam.workloadIdentityPoolAdmin",
    "roles/resourcemanager.projectIamAdmin",
    "roles/run.admin",
    "roles/secretmanager.admin",
    "roles/serviceusage.serviceUsageAdmin",
    "roles/storage.admin",
  ]
}

variable "labels" {
  description = "Labels applied to the state bucket."
  type        = map(string)
  default     = {}
}
