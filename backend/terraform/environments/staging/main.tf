# Staging Environment Configuration
# Similar to production but with cost optimizations

# Inherit from production configuration
module "prod_config" {
  source = "../prod"
}

# Override specific values for staging
locals {
  # Use smaller instance sizes for staging
  container_cpu    = 1024  # 1 vCPU
  container_memory = 2048  # 2 GB
  min_instances    = 2     # Less than production
  max_instances    = 10    # Less than production
  
  # Use cheaper Redis instance
  redis_node_type = "cache.t3.small"
  redis_num_nodes = 1  # Single node is fine for staging
}