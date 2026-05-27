

resource "google_service_account" "run" {
  account_id   = "${var.name}-run"
  display_name = "CRF runtime SA"
}

locals {
  build_roles = [
    "roles/cloudbuild.builds.builder",
    "roles/logging.logWriter",
    "roles/storage.objectViewer",
    "roles/artifactregistry.writer"
  ]
}



