resource "random_id" "kr" {
  byte_length = 2
}

resource "google_kms_key_ring" "kr" {
  count    = var.enable_cmek ? 1 : 0
  name     = "${var.name}-kr-${random_id.kr.hex}"
  location = var.region
}

resource "google_kms_crypto_key" "cmek" {
  count    = var.enable_cmek ? 1 : 0
  name     = "${var.name}-cmek"
  key_ring = google_kms_key_ring.kr[0].id
  purpose  = "ENCRYPT_DECRYPT"
}

locals {
  pn = data.google_project.this.number

  cmek_agents = var.enable_cmek ? [
    "serviceAccount:service-${local.pn}@gcf-admin-robot.iam.gserviceaccount.com",
    "serviceAccount:service-${local.pn}@gcp-sa-artifactregistry.iam.gserviceaccount.com",
    "serviceAccount:service-${local.pn}@serverless-robot-prod.iam.gserviceaccount.com",
    "serviceAccount:service-${local.pn}@gs-project-accounts.iam.gserviceaccount.com"
  ] : []
}

resource "google_kms_crypto_key_iam_member" "cmek_users" {
  for_each = toset(local.cmek_agents)

  crypto_key_id = google_kms_crypto_key.cmek[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = each.value
}
