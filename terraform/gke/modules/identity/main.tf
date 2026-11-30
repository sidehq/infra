data "google_project" "this" {
  project_id = var.project
}

# Una GSA por namespace: si se compromete una KSA, solo expone los secrets de su app
resource "google_service_account" "this" {
  for_each     = var.workload_identities
  project      = var.project
  account_id   = "eso-${each.key}"
  display_name = "ESO de ${each.value.namespace}"
}

resource "google_project_iam_member" "secret_accessor" {
  for_each = var.workload_identities
  project  = var.project
  role     = "roles/secretmanager.secretAccessor"
  member   = google_service_account.this[each.key].member

  condition {
    title      = "secrets-${each.key}"
    expression = "resource.name.startsWith(\"projects/${data.google_project.this.number}/secrets/${each.value.secret_prefix}\")"
  }
}

# Solo la KSA eso-<app> de su namespace puede actuar como la GSA
resource "google_service_account_iam_member" "workload_identity" {
  for_each           = var.workload_identities
  service_account_id = google_service_account.this[each.key].id
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.workload_pool}[${each.value.namespace}/eso-${each.key}]"
}
