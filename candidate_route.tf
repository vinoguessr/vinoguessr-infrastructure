resource "google_compute_region_network_endpoint_group" "api_candidate" {
  count      = var.enable_api_candidate_route ? 1 : 0
  depends_on = [google_project_service.required]

  name                  = "${var.service_name}-candidate-neg"
  description           = "Serverless NEG for the candidate tag on ${google_cloud_run_v2_service.api.name}."
  network_endpoint_type = "SERVERLESS"
  region                = var.region

  cloud_run {
    service = google_cloud_run_v2_service.api.name
    tag     = "candidate"
  }
}

resource "google_compute_backend_service" "api_candidate" {
  count      = var.enable_api_candidate_route ? 1 : 0
  depends_on = [google_project_service.required]

  name                  = "${var.service_name}-candidate-backend"
  description           = "Backend for candidate API verification on ${var.api_hostname}/__candidate/."
  load_balancing_scheme = "EXTERNAL_MANAGED"
  protocol              = "HTTP"
  security_policy       = google_compute_security_policy.api.id
  timeout_sec           = 30

  backend {
    group = google_compute_region_network_endpoint_group.api_candidate[0].id
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }
}
