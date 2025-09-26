# Main compute module that delegates to provider-specific implementations

locals {
  common_tags = merge(
    var.tags,
    {
      Module      = "compute"
      Environment = var.environment
      Project     = var.project_name
    }
  )
}

# AWS ECS
module "aws_compute" {
  source = "./aws"
  count  = var.cloud_provider == "aws" ? 1 : 0

  environment                = var.environment
  project_name              = var.project_name
  region                    = var.region
  vpc_id                    = var.vpc_id
  private_subnet_ids        = var.private_subnet_ids
  public_subnet_ids         = var.public_subnet_ids
  container_image           = var.container_image
  container_port            = var.container_port
  container_cpu             = var.container_cpu
  container_memory          = var.container_memory
  min_instances             = var.min_instances
  max_instances             = var.max_instances
  health_check_path         = var.health_check_path
  environment_variables     = var.environment_variables
  secrets                   = var.secrets
  enable_https              = var.enable_https
  ssl_certificate_arn       = var.ssl_certificate_arn
  domain_name              = var.domain_name
  ecs_task_execution_role_arn = var.aws_ecs_task_execution_role_arn
  ecs_cluster_name         = var.aws_ecs_cluster_name
  tags                     = local.common_tags
}

# GCP GKE
module "gcp_compute" {
  source = "./gcp"
  count  = var.cloud_provider == "gcp" ? 1 : 0

  environment              = var.environment
  project_name            = var.project_name
  project_id              = var.gcp_project_id
  region                  = var.region
  network_id              = var.vpc_id
  private_subnet_ids      = var.private_subnet_ids
  public_subnet_ids       = var.public_subnet_ids
  container_image         = var.container_image
  container_port          = var.container_port
  container_cpu           = var.container_cpu
  container_memory        = var.container_memory
  min_instances           = var.min_instances
  max_instances           = var.max_instances
  health_check_path       = var.health_check_path
  environment_variables   = var.environment_variables
  secrets                 = var.secrets
  enable_https            = var.enable_https
  ssl_certificate_name    = var.ssl_certificate_arn
  domain_name            = var.domain_name
  service_account_email   = var.gcp_service_account_email
  labels                  = local.common_tags
}

# Azure AKS
module "azure_compute" {
  source = "./azure"
  count  = var.cloud_provider == "azure" ? 1 : 0

  environment              = var.environment
  project_name            = var.project_name
  resource_group_name     = var.azure_resource_group_name
  location                = var.azure_location != "" ? var.azure_location : var.region
  vnet_id                 = var.vpc_id
  private_subnet_ids      = var.private_subnet_ids
  public_subnet_ids       = var.public_subnet_ids
  container_image         = var.container_image
  container_port          = var.container_port
  container_cpu           = var.container_cpu
  container_memory        = var.container_memory
  min_instances           = var.min_instances
  max_instances           = var.max_instances
  health_check_path       = var.health_check_path
  environment_variables   = var.environment_variables
  secrets                 = var.secrets
  enable_https            = var.enable_https
  ssl_certificate_name    = var.ssl_certificate_arn
  domain_name            = var.domain_name
  tags                    = local.common_tags
}