# Main networking module that delegates to provider-specific implementations

locals {
  common_tags = merge(
    var.tags,
    {
      Module      = "networking"
      Environment = var.environment
      Project     = var.project_name
    }
  )
}

# AWS Networking
module "aws_networking" {
  source = "./aws"
  count  = var.cloud_provider == "aws" ? 1 : 0

  environment              = var.environment
  project_name            = var.project_name
  region                  = var.region
  vpc_cidr                = var.vpc_cidr
  availability_zones      = var.availability_zones
  enable_nat_gateway      = var.enable_nat_gateway
  single_nat_gateway      = var.single_nat_gateway
  enable_dns_hostnames    = var.aws_enable_dns_hostnames
  enable_dns_support      = var.aws_enable_dns_support
  tags                    = local.common_tags
}

# GCP Networking
module "gcp_networking" {
  source = "./gcp"
  count  = var.cloud_provider == "gcp" ? 1 : 0

  environment         = var.environment
  project_name       = var.project_name
  project_id         = var.gcp_project_id
  region             = var.region
  network_cidr       = var.vpc_cidr
  zones              = var.availability_zones
  enable_nat_gateway = var.enable_nat_gateway
  enable_flow_logs   = var.gcp_enable_flow_logs
  labels             = local.common_tags
}

# Azure Networking
module "azure_networking" {
  source = "./azure"
  count  = var.cloud_provider == "azure" ? 1 : 0

  environment              = var.environment
  project_name            = var.project_name
  resource_group_name     = var.azure_resource_group_name
  location                = var.azure_location != "" ? var.azure_location : var.region
  vnet_cidr               = var.vpc_cidr
  enable_nat_gateway      = var.enable_nat_gateway
  tags                    = local.common_tags
}