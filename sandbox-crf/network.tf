resource "google_compute_network" "vpc" {
  name                    = "${var.name}-vpc"
  auto_create_subnetworks = false

  depends_on = [
    google_project_service.apis
  ]
}

# /25 minimum required by the design (Direct VPC Egress sizing)
resource "google_compute_subnetwork" "fn" {
  name          = "${var.name}-fn"
  ip_cidr_range = "10.20.0.0/25"
  region        = var.region
  network       = google_compute_network.vpc.id

  private_ip_google_access = true
}