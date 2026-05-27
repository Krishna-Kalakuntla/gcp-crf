resource "google_cloudfunctions2_function" "fn" {
  name     = var.name
  location = var.region

  description = "Sandbox CRF internal-only, Direct VPC egress, CMEK"

  kms_key_name = var.enable_cmek ? google_kms_crypto_key.cmek[0].id : null

  build_config {
    runtime     = "python311"
    entry_point = "hello_http"


    docker_repository = google_artifact_registry_repository.images.id

    source {
      storage_source {
        bucket = google_storage_bucket.src.name
        object = google_storage_bucket_object.src.name
      }
    }
  }

 service_config {
  service_account_email = google_service_account.run.email

  available_memory                 = "512M"
  available_cpu                    = "1"
  max_instance_count               = 10
  max_instance_request_concurrency = 50
  timeout_seconds                  = 60

  ingress_settings = "ALLOW_INTERNAL_ONLY"
  direct_vpc_egress = "VPC_EGRESS_ALL_TRAFFIC"
  direct_vpc_network_interface {
    network = google_compute_network.vpc.id
    subnetwork = google_compute_subnetwork.fn.id
  }
  }

depends_on = [
    
    google_kms_crypto_key_iam_member.cmek_users
  ]
}

output "function_uri" {
  value = google_cloudfunctions2_function.fn.service_config[0].uri
}

output "function_name" {
  value = google_cloudfunctions2_function.fn.name
}

output "runtime_sa" {
  value = google_service_account.run.email
}