# Database Module - Redis Cache

locals {
  common_tags = merge(
    var.tags,
    {
      Module      = "database"
      Environment = var.environment
      Project     = var.project_name
    }
  )
}

# AWS ElastiCache Redis
module "aws_redis" {
  source = "./aws"
  count  = var.cloud_provider == "aws" && var.enable_redis ? 1 : 0

  environment        = var.environment
  project_name       = var.project_name
  vpc_id             = var.vpc_id
  subnet_ids         = var.subnet_ids
  node_type          = var.redis_node_type
  num_cache_nodes    = var.redis_num_nodes
  engine_version     = var.redis_version
  port               = var.redis_port
  tags               = local.common_tags
}

# GCP Memorystore Redis
module "gcp_redis" {
  source = "./gcp"
  count  = var.cloud_provider == "gcp" && var.enable_redis ? 1 : 0

  environment        = var.environment
  project_name       = var.project_name
  project_id         = var.gcp_project_id
  region             = var.region
  network_id         = var.vpc_id
  tier               = var.redis_tier
  memory_size_gb     = var.redis_memory_size_gb
  redis_version      = var.redis_version
  labels             = local.common_tags
}

# Azure Cache for Redis
module "azure_redis" {
  source = "./azure"
  count  = var.cloud_provider == "azure" && var.enable_redis ? 1 : 0

  environment         = var.environment
  project_name        = var.project_name
  resource_group_name = var.azure_resource_group_name
  location            = var.azure_location != "" ? var.azure_location : var.region
  subnet_id           = var.subnet_ids[0]
  sku_name            = var.redis_sku
  family              = var.redis_family
  capacity            = var.redis_capacity
  redis_version       = var.redis_version
  tags                = local.common_tags
}