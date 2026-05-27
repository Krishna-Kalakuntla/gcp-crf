/* resource "google_project_iam_audit_config" "cf" {
  project = var.project_id
  service = "cloudfunctions.googleapis.com"

  dynamic "audit_log_config" {
    for_each = toset([
      "ADMIN_READ",
      "DATA_READ",
      "DATA_WRITE"
    ])

    content {
      log_type = audit_log_config.value
    }
  }
} */