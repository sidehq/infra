resource "google_compute_network" "vpc" {
  name                    = "${var.name}-vpc"
  project                 = var.project
  routing_mode            = "GLOBAL"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "nodes" {
  name          = "${var.name}-nodes"
  project       = var.project
  region        = var.region
  network       = google_compute_network.vpc.id
  ip_cidr_range = var.nodes_cidr

  # Los nodos no tienen IP pública: las APIs de Google van por la red interna, sin pasar por el NAT
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_10_MIN"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }

  secondary_ip_range {
    range_name    = "${var.name}-pods"
    ip_cidr_range = var.pods_cidr
  }

  secondary_ip_range {
    range_name    = "${var.name}-services"
    ip_cidr_range = var.services_cidr
  }
}

# IP fija de salida, para poder ponerla en allowlists de terceros
resource "google_compute_address" "nat" {
  name    = "${var.name}-nat"
  project = var.project
  region  = var.region
}

resource "google_compute_router" "this" {
  name    = "${var.name}-router"
  project = var.project
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "this" {
  name    = "${var.name}-nat"
  project = var.project
  region  = var.region
  router  = google_compute_router.this.name

  nat_ip_allocate_option             = "MANUAL_ONLY"
  nat_ips                            = [google_compute_address.nat.self_link]
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.nodes.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  # Un solo nodo con todos los pods detrás: los puertos crecen según la demanda
  enable_dynamic_port_allocation      = true
  enable_endpoint_independent_mapping = false
  min_ports_per_vm                    = 64
  max_ports_per_vm                    = 4096

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
