output "network_id" {
  description = "ID of the VPC network"
  value       = google_compute_network.main.id
}

output "network_self_link" {
  description = "Self link of the VPC network"
  value       = google_compute_network.main.self_link
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = google_compute_subnetwork.public[*].id
}

output "public_subnet_self_links" {
  description = "Self links of public subnets"
  value       = google_compute_subnetwork.public[*].self_link
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = google_compute_subnetwork.private[*].id
}

output "private_subnet_self_links" {
  description = "Self links of private subnets"
  value       = google_compute_subnetwork.private[*].self_link
}

output "nat_gateway_ips" {
  description = "IPs of Cloud NAT (if enabled)"
  value       = var.enable_nat_gateway ? [google_compute_router_nat.main[0].name] : []
}

output "router_name" {
  description = "Name of the Cloud Router"
  value       = var.enable_nat_gateway ? google_compute_router.main[0].name : ""
}

output "firewall_rules" {
  description = "Map of firewall rules"
  value = {
    allow_internal      = google_compute_firewall.allow_internal.self_link
    allow_ssh          = google_compute_firewall.allow_ssh.self_link
    allow_health_checks = google_compute_firewall.allow_health_checks.self_link
    allow_http_https   = google_compute_firewall.allow_http_https.self_link
  }
}

output "zones" {
  description = "List of zones used"
  value       = local.zones
}