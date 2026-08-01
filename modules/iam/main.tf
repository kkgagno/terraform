locals {
  service_account_roles = flatten([
    for account_id, account in var.service_accounts : [
      for role in account.project_roles : {
        key        = "${account_id}:${role}"
        account_id = account_id
        role       = role
      }
    ]
  ])

  project_members = flatten([
    for role, members in var.project_members : [
      for member in members : {
        key    = "${role}:${member}"
        role   = role
        member = member
      }
    ]
  ])
}

resource "google_service_account" "account" {
  for_each = var.service_accounts

  project      = var.project_id
  account_id   = each.key
  display_name = coalesce(each.value.display_name, each.key)
  description  = each.value.description
  disabled     = each.value.disabled
}

resource "google_project_iam_member" "service_account_role" {
  for_each = { for binding in local.service_account_roles : binding.key => binding }

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.account[each.value.account_id].email}"
}

resource "google_project_iam_member" "member" {
  for_each = { for binding in local.project_members : binding.key => binding }

  project = var.project_id
  role    = each.value.role
  member  = each.value.member
}

resource "google_project_iam_custom_role" "role" {
  for_each = var.custom_roles

  project     = var.project_id
  role_id     = each.key
  title       = each.value.title
  description = each.value.description
  permissions = each.value.permissions
  stage       = each.value.stage
}
