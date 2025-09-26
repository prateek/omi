# Shared variables across all environments
# This file should be symlinked or copied to each environment directory

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "omi-backend"
}

variable "cloud_provider" {
  description = "Cloud provider to use (aws, gcp, azure)"
  type        = string
}

variable "region" {
  description = "Cloud provider region"
  type        = string
}

# Networking
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
  default     = true
}

# Container
variable "container_image" {
  description = "Docker image for the backend"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
  default     = 8080
}

variable "container_cpu" {
  description = "CPU units for the container"
  type        = number
}

variable "container_memory" {
  description = "Memory for the container in MB"
  type        = number
}

variable "min_instances" {
  description = "Minimum number of instances"
  type        = number
}

variable "max_instances" {
  description = "Maximum number of instances"
  type        = number
}

variable "health_check_path" {
  description = "Health check path"
  type        = string
  default     = "/health"
}

# Domain
variable "domain_name" {
  description = "Domain name for the backend API"
  type        = string
  default     = ""
}

variable "enable_https" {
  description = "Enable HTTPS"
  type        = bool
  default     = true
}

variable "ssl_certificate_arn" {
  description = "ARN/ID of SSL certificate"
  type        = string
  default     = ""
}

# Database
variable "enable_redis" {
  description = "Enable Redis cache"
  type        = bool
  default     = true
}

variable "redis_node_type" {
  description = "Redis node type"
  type        = string
  default     = "cache.t3.micro"
}

# Security
variable "enable_waf" {
  description = "Enable Web Application Firewall (AWS only)"
  type        = bool
  default     = false
}

# Monitoring
variable "enable_monitoring" {
  description = "Enable monitoring and logging"
  type        = bool
  default     = true
}

# Application Config
variable "environment_variables" {
  description = "Environment variables for the container"
  type        = map(string)
  default     = {}
}

# Secrets
variable "openai_api_key_secret_name" {
  description = "Name of the secret containing OpenAI API key"
  type        = string
}

variable "deepgram_api_key_secret_name" {
  description = "Name of the secret containing Deepgram API key"
  type        = string
}

variable "pinecone_api_key_secret_name" {
  description = "Name of the secret containing Pinecone API key"
  type        = string
}

variable "firebase_service_account_secret_name" {
  description = "Name of the secret containing Firebase service account JSON"
  type        = string
}

# AWS Specific
variable "aws_ecs_task_execution_role_arn" {
  description = "ARN of the ECS task execution role"
  type        = string
  default     = ""
}

# GCP Specific
variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
  default     = ""
}

variable "gcp_service_account_email" {
  description = "Service account email for GKE workloads"
  type        = string
  default     = ""
}

# Azure Specific
variable "azure_resource_group_name" {
  description = "Azure resource group name"
  type        = string
  default     = ""
}

variable "azure_location" {
  description = "Azure location"
  type        = string
  default     = ""
}

# Tags
variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}