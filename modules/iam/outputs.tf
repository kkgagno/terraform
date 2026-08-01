output "service_accounts" {
  description = "Created service accounts keyed by account ID."
  value = {
    for account_id, account in google_service_account.account : account_id => {
      email  = account.email
      id     = account.id
      member = account.member
      name   = account.name
    }
  }
}

output "custom_role_names" {
  description = "Fully-qualified custom role names keyed by role ID."
  value       = { for role_id, role in google_project_iam_custom_role.role : role_id => role.name }
}
