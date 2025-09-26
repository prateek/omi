# Azure Provider Configuration

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

# Azure-specific variables
variable "azure_resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = ""
}

variable "azure_vnet_cidr" {
  description = "CIDR block for VNet"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azure_location" {
  description = "Azure location"
  type        = string
  default     = ""
}

variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
  default     = ""
}

variable "azure_ssl_certificate_name" {
  description = "Name of the SSL certificate in Azure Key Vault"
  type        = string
  default     = ""
}

# Data sources
data "azurerm_subscription" "current" {}

data "azurerm_client_config" "current" {}

# Locals for Azure
locals {
  azure_location        = var.azure_location != "" ? var.azure_location : var.region
  azure_subscription_id = data.azurerm_subscription.current.subscription_id
  azure_tenant_id       = data.azurerm_client_config.current.tenant_id
  azure_resource_group  = var.azure_resource_group_name != "" ? var.azure_resource_group_name : "${var.project_name}-${var.environment}-rg"
}