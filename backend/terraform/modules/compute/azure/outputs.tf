output "cluster_name" {
  description = "Name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.name
}

output "cluster_endpoint" {
  description = "Endpoint of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.kube_config.0.host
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

output "kubeconfig_path" {
  description = "Path to the kubeconfig file"
  value       = local_file.kubeconfig.filename
}

output "acr_login_server" {
  description = "ACR login server (if created)"
  value       = length(azurerm_container_registry.main) > 0 ? azurerm_container_registry.main[0].login_server : ""
}