variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "network_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "zones" {
  description = "List of GCP zones"
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Enable Cloud NAT for private subnets"
  type        = bool
}

variable "enable_flow_logs" {
  description = "Enable VPC flow logs"
  type        = bool
}

variable "labels" {
  description = "Labels to apply to resources"
  type        = map(string)
  default     = {}
}