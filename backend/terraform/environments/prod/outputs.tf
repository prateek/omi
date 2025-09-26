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
    Production Environment Deployed Successfully!
    
    Backend URL: ${module.compute.service_url}
    
    IMPORTANT PRODUCTION NOTES:
    
    1. DNS Configuration:
       - Point your domain (${var.domain_name}) to: ${module.compute.load_balancer_endpoint}
       - Use CNAME record for the domain
    
    2. SSL Certificate:
       - Ensure SSL certificate is valid and matches your domain
       - Certificate ARN: ${var.ssl_certificate_arn}
    
    3. Monitoring:
       - Set up alerts for application errors
       - Monitor CPU and memory utilization
       - Configure uptime monitoring for ${module.compute.service_url}
    
    4. Security:
       - Review security group rules
       - Ensure secrets are properly rotated
       - Enable AWS WAF if not already enabled
    
    5. Backup:
       - Verify Redis backups are configured
       - Test disaster recovery procedures
    
    6. Logs:
       - AWS: CloudWatch Logs group: /ecs/${var.project_name}-${var.environment}
       - GCP: Use Cloud Logging
       - Azure: Use Azure Monitor
  EOT
}