output "cluster_name" {
  description = "Name of the GKE cluster"
  value       = google_container_cluster.main.name
}

output "cluster_endpoint" {
  description = "Endpoint of the GKE cluster"
  value       = google_container_cluster.main.endpoint
}

output "service_name" {
  description = "Name of the Kubernetes service"
  value       = kubernetes_service.main.metadata[0].name
}

output "load_balancer_ip" {
  description = "IP address of the load balancer"
  value       = length(kubernetes_service.main.status) > 0 ? kubernetes_service.main.status[0].load_balancer[0].ingress[0].ip : ""
}

output "deployment_name" {
  description = "Name of the Kubernetes deployment"
  value       = kubernetes_deployment.main.metadata[0].name
}

output "autoscaling_name" {
  description = "Name of the HPA"
  value       = kubernetes_horizontal_pod_autoscaler.main.metadata[0].name
}