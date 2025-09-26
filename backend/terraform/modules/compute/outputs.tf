output "load_balancer_endpoint" {
  description = "Endpoint of the load balancer"
  value = coalesce(
    try(module.aws_compute[0].load_balancer_dns, ""),
    try(module.gcp_compute[0].load_balancer_ip, ""),
    try(module.azure_compute[0].load_balancer_ip, "")
  )
}

output "service_name" {
  description = "Name of the compute service"
  value = coalesce(
    try(module.aws_compute[0].service_name, ""),
    try(module.gcp_compute[0].service_name, ""),
    try(module.azure_compute[0].service_name, "")
  )
}

output "cluster_name" {
  description = "Name of the cluster"
  value = coalesce(
    try(module.aws_compute[0].cluster_name, ""),
    try(module.gcp_compute[0].cluster_name, ""),
    try(module.azure_compute[0].cluster_name, "")
  )
}

output "cluster_endpoint" {
  description = "Endpoint of the cluster"
  value = coalesce(
    try(module.aws_compute[0].cluster_arn, ""),
    try(module.gcp_compute[0].cluster_endpoint, ""),
    try(module.azure_compute[0].cluster_endpoint, "")
  )
}

output "autoscaling_target" {
  description = "Autoscaling target resource"
  value = coalesce(
    try(module.aws_compute[0].autoscaling_target, ""),
    try(module.gcp_compute[0].autoscaling_name, ""),
    try(module.azure_compute[0].autoscaling_name, "")
  )
}

output "service_url" {
  description = "Full URL of the deployed service"
  value = var.domain_name != "" ? "https://${var.domain_name}" : coalesce(
    try("http://${module.aws_compute[0].load_balancer_dns}", ""),
    try("http://${module.gcp_compute[0].load_balancer_ip}", ""),
    try("http://${module.azure_compute[0].load_balancer_ip}", "")
  )
}