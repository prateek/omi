# Development Environment Configuration

terraform {
  # Configure your backend state storage here
  # Example for AWS S3:
  # backend "s3" {
  #   bucket = "your-terraform-state-bucket"
  #   key    = "omi-backend/dev/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

# Include the root module configurations
module "root" {
  source = "../.."
}

# Provider configuration based on selected cloud provider
provider "aws" {
  count  = var.cloud_provider == "aws" ? 1 : 0
  region = var.region
}

provider "google" {
  count   = var.cloud_provider == "gcp" ? 1 : 0
  project = var.gcp_project_id
  region  = var.region
}

provider "azurerm" {
  count = var.cloud_provider == "azure" ? 1 : 0
  features {}
}

# Networking
module "networking" {
  source = "../../modules/networking"

  environment               = var.environment
  project_name             = var.project_name
  cloud_provider           = var.cloud_provider
  region                   = var.region
  vpc_cidr                 = var.vpc_cidr
  enable_nat_gateway       = var.enable_nat_gateway
  single_nat_gateway       = true  # Save costs in dev
  tags                     = local.common_tags

  # Provider-specific variables
  gcp_project_id            = var.gcp_project_id
  azure_resource_group_name = var.azure_resource_group_name
  azure_location           = var.azure_location
}

# Compute
module "compute" {
  source = "../../modules/compute"

  environment          = var.environment
  project_name        = var.project_name
  cloud_provider      = var.cloud_provider
  region              = var.region
  vpc_id              = module.networking.vpc_id
  private_subnet_ids  = module.networking.private_subnet_ids
  public_subnet_ids   = module.networking.public_subnet_ids
  container_image     = var.container_image
  container_port      = var.container_port
  container_cpu       = var.container_cpu
  container_memory    = var.container_memory
  min_instances       = var.min_instances
  max_instances       = var.max_instances
  health_check_path   = var.health_check_path
  environment_variables = local.app_environment_variables
  secrets             = local.app_secrets
  enable_https        = var.enable_https
  ssl_certificate_arn = var.ssl_certificate_arn
  domain_name        = var.domain_name
  tags               = local.common_tags

  # Provider-specific variables
  aws_ecs_task_execution_role_arn = var.aws_ecs_task_execution_role_arn
  gcp_project_id                  = var.gcp_project_id
  gcp_service_account_email       = var.gcp_service_account_email
  azure_resource_group_name       = var.azure_resource_group_name
  azure_location                  = var.azure_location
}

# Database
module "database" {
  source = "../../modules/database"

  environment              = var.environment
  project_name            = var.project_name
  cloud_provider          = var.cloud_provider
  region                  = var.region
  vpc_id                  = module.networking.vpc_id
  subnet_ids              = module.networking.private_subnet_ids
  enable_redis            = var.enable_redis
  redis_node_type         = var.redis_node_type
  redis_num_nodes         = 1  # Single node for dev
  tags                    = local.common_tags

  # Provider-specific variables
  gcp_project_id            = var.gcp_project_id
  azure_resource_group_name = var.azure_resource_group_name
  azure_location           = var.azure_location
}

# Local variables
locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    }
  )

  # Environment variables for the application
  app_environment_variables = merge(
    var.environment_variables,
    {
      ENVIRONMENT = var.environment
      REDIS_URL   = var.enable_redis ? module.database.redis_connection_string : ""
    }
  )

  # Secrets references (these should exist in your secrets manager)
  app_secrets = var.cloud_provider == "aws" ? {
    OPENAI_API_KEY    = "arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:${var.openai_api_key_secret_name}"
    DEEPGRAM_API_KEY  = "arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:${var.deepgram_api_key_secret_name}"
    PINECONE_API_KEY  = "arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:${var.pinecone_api_key_secret_name}"
    SERVICE_ACCOUNT_JSON = "arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:${var.firebase_service_account_secret_name}"
  } : {}
}

# Data sources
data "aws_caller_identity" "current" {
  count = var.cloud_provider == "aws" ? 1 : 0
}