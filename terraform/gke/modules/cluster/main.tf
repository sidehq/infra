# Cuenta propia para los nodos en vez de la default de Compute (que tiene Editor)
resource "google_service_account" "nodes" {
  project      = var.project
  account_id   = "${var.name}-gke-nodes"
  display_name = "Nodos de GKE (${var.name})"
}

resource "google_project_iam_member" "nodes" {
  project = var.project
  role    = "roles/container.defaultNodeServiceAccount"
  member  = "serviceAccount:${google_service_account.nodes.email}"
}

resource "google_container_cluster" "this" {
  name     = var.name
  project  = var.project
  location = var.zone

  remove_default_node_pool = true
  initial_node_count       = 1

  network    = var.network
  subnetwork = var.subnetwork

  default_max_pods_per_node = var.max_pods_per_node

  # Dataplane V2 (Cilium): sin él GKE ignora las NetworkPolicies en silencio
  datapath_provider = "ADVANCED_DATAPATH"

  ip_allocation_policy {
    cluster_secondary_range_name  = var.pods_range
    services_secondary_range_name = var.svc_range
  }

  workload_identity_config {
    workload_pool = "${var.project}.svc.id.goog"
  }

  # Las métricas las junta el kube-prometheus-stack del cluster: sin la recolección duplicada de Managed Prometheus
  monitoring_config {
    enable_components = ["SYSTEM_COMPONENTS"]
    managed_prometheus {
      enabled = false
    }
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = true
  }

  # kubectl entra por el endpoint DNS, autenticado con IAM: sin allowlist de IPs
  control_plane_endpoints_config {
    dns_endpoint_config {
      allow_external_traffic = true
    }
  }

  deletion_protection = false
}

resource "google_container_node_pool" "nodes" {
  for_each = var.node_pools

  name       = "${var.name}-${each.key}"
  project    = var.project
  location   = var.zone
  cluster    = google_container_cluster.this.name
  node_count = each.value.node_count

  node_config {
    spot            = true
    machine_type    = each.value.machine_type
    disk_size_gb    = var.disk_size
    service_account = google_service_account.nodes.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    # Los pods ven el metadata server de GKE, no el de la VM: sin binding de KSA no obtienen credenciales
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  depends_on = [google_project_iam_member.nodes]
}
