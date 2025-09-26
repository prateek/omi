output "backend_url" {
  description = "URL of the deployed backend"
  value       = module.compute.service_url
}

output "load_balancer_endpoint" {
  description = "Load balancer endpoint"
  value       = module.compute.load_balancer_endpoint
}

output "vpc_id" {
  description = "VPC/VNet ID"
  value       = module.networking.vpc_id
}

output "redis_endpoint" {
  description = "Redis endpoint"
  value       = var.enable_redis ? module.database.redis_endpoint : "Redis not enabled"
  sensitive   = true
}

output "cluster_name" {
  description = "Name of the compute cluster"
  value       = module.compute.cluster_name
}

output "deployment_instructions" {
  description = "Instructions for accessing the deployment"
  value = <<-EOT
    Development Environment Deployed Successfully!
    
    Backend URL: ${module.compute.service_url}
    
    To access the backend:
    1. Ensure your API client points to: ${module.compute.service_url}
    2. Use the ADMIN_KEY configured in your environment variables
    
    To view logs:
    - AWS: Check CloudWatch Logs group: /ecs/${var.project_name}-${var.environment}
    - GCP: Use 'gcloud logging read' or Cloud Console
    - Azure: Use 'az monitor log-analytics query' or Azure Portal
    
    To scale the deployment:
    - Update min_instances and max_instances in terraform.tfvars
    - Run: terraform apply
  EOT
}