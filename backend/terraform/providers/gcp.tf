# GCP Provider Configuration

provider "google" {
  project = var.gcp_project_id
  region  = var.region
}

provider "google-beta" {
  project = var.gcp_project_id
  region  = var.region
}

# GCP-specific variables
variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
}

variable "gcp_network_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "gcp_zones" {
  description = "GCP zones to use"
  type        = list(string)
  default     = []
}

variable "gcp_service_account_email" {
  description = "Service account email for the backend"
  type        = string
  default     = ""
}

variable "gcp_ssl_certificate_name" {
  description = "Name of the SSL certificate in GCP"
  type        = string
  default     = ""
}

# Data sources
data "google_project" "current" {
  project_id = var.gcp_project_id
}

data "google_compute_zones" "available" {
  project = var.gcp_project_id
  region  = var.region
  status  = "UP"
}

# Locals for GCP
locals {
  gcp_zones      = length(var.gcp_zones) > 0 ? var.gcp_zones : data.google_compute_zones.available.names
  gcp_project_id = var.gcp_project_id
  gcp_region     = var.region
}