# GCP Networking Module

locals {
  zones = length(var.zones) > 0 ? var.zones : data.google_compute_zones.available.names
  
  # Calculate subnet CIDR blocks
  subnet_count         = length(local.zones)
  subnet_newbits       = ceil(log(subnet_count * 2, 2))
  public_subnet_cidrs  = [for i in range(subnet_count) : cidrsubnet(var.network_cidr, subnet_newbits, i)]
  private_subnet_cidrs = [for i in range(subnet_count) : cidrsubnet(var.network_cidr, subnet_newbits, i + subnet_count)]
}

# Data source for zones
data "google_compute_zones" "available" {
  project = var.project_id
  region  = var.region
  status  = "UP"
}

# VPC Network
resource "google_compute_network" "main" {
  project                 = var.project_id
  name                    = "${var.project_name}-${var.environment}-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

# Public Subnets
resource "google_compute_subnetwork" "public" {
  count = length(local.zones)

  project       = var.project_id
  name          = "${var.project_name}-${var.environment}-public-${count.index + 1}"
  network       = google_compute_network.main.self_link
  region        = var.region
  ip_cidr_range = local.public_subnet_cidrs[count.index]

  private_ip_google_access = true

  log_config {
    aggregation_interval = var.enable_flow_logs ? "INTERVAL_5_SEC" : null
    flow_sampling        = var.enable_flow_logs ? 0.5 : null
    metadata             = var.enable_flow_logs ? "INCLUDE_ALL_METADATA" : null
  }
}

# Private Subnets
resource "google_compute_subnetwork" "private" {
  count = length(local.zones)

  project       = var.project_id
  name          = "${var.project_name}-${var.environment}-private-${count.index + 1}"
  network       = google_compute_network.main.self_link
  region        = var.region
  ip_cidr_range = local.private_subnet_cidrs[count.index]

  private_ip_google_access = true

  log_config {
    aggregation_interval = var.enable_flow_logs ? "INTERVAL_5_SEC" : null
    flow_sampling        = var.enable_flow_logs ? 0.5 : null
    metadata             = var.enable_flow_logs ? "INCLUDE_ALL_METADATA" : null
  }
}

# Cloud Router (required for NAT)
resource "google_compute_router" "main" {
  count = var.enable_nat_gateway ? 1 : 0

  project = var.project_id
  name    = "${var.project_name}-${var.environment}-router"
  network = google_compute_network.main.self_link
  region  = var.region

  bgp {
    asn = 64514
  }
}

# Cloud NAT
resource "google_compute_router_nat" "main" {
  count = var.enable_nat_gateway ? 1 : 0

  project                            = var.project_id
  name                               = "${var.project_name}-${var.environment}-nat"
  router                             = google_compute_router.main[0].name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  dynamic "subnetwork" {
    for_each = google_compute_subnetwork.private
    content {
      name                    = subnetwork.value.self_link
      source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
    }
  }

  log_config {
    enable = var.enable_flow_logs
    filter = var.enable_flow_logs ? "ALL" : null
  }
}

# Firewall Rules

# Allow internal communication
resource "google_compute_firewall" "allow_internal" {
  project = var.project_id
  name    = "${var.project_name}-${var.environment}-allow-internal"
  network = google_compute_network.main.self_link

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = concat(local.public_subnet_cidrs, local.private_subnet_cidrs)
  priority      = 1000
}

# Allow SSH from specific IPs (customize as needed)
resource "google_compute_firewall" "allow_ssh" {
  project = var.project_id
  name    = "${var.project_name}-${var.environment}-allow-ssh"
  network = google_compute_network.main.self_link

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]  # Restrict this in production
  target_tags   = ["ssh-allowed"]
  priority      = 1001
}

# Allow HTTP/HTTPS for load balancer health checks
resource "google_compute_firewall" "allow_health_checks" {
  project = var.project_id
  name    = "${var.project_name}-${var.environment}-allow-health-checks"
  network = google_compute_network.main.self_link

  allow {
    protocol = "tcp"
    ports    = ["80", "443", "8080"]
  }

  # Google Cloud health check ranges
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"]
  target_tags   = ["health-check-allowed"]
  priority      = 1002
}

# Allow HTTP/HTTPS from internet (for public services)
resource "google_compute_firewall" "allow_http_https" {
  project = var.project_id
  name    = "${var.project_name}-${var.environment}-allow-http-https"
  network = google_compute_network.main.self_link

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-https-allowed"]
  priority      = 1003
}