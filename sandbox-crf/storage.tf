resource "google_storage_bucket" "src" {
  name                        = "${var.project_id}-${var.name}-src"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  dynamic "encryption" {
    for_each = var.enable_cmek ? [1] : []
    content {
      default_kms_key_name = google_kms_crypto_key.cmek[0].id
    }
  }

  depends_on = [
    google_kms_crypto_key_iam_member.cmek_users
  ]
}

data "archive_file" "src" {
  type        = "zip"
  source_dir  = "${path.module}/../src"
  output_path = "${path.module}/build/src.zip"
}

resource "google_storage_bucket_object" "src" {
  name   = "src-${data.archive_file.src.output_md5}.zip"
  bucket = google_storage_bucket.src.name
  source = data.archive_file.src.output_path
}

resource "google_artifact_registry_repository" "images" {
  location      = var.region
  repository_id = "${var.name}-images"
  format        = "DOCKER"

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.cmek[0].id : null

  depends_on = [
    google_kms_crypto_key_iam_member.cmek_users
  ]
}