# Common variables used across all providers

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "omi-backend"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "region" {
  description = "Cloud provider region"
  type        = string
}

variable "cloud_provider" {
  description = "Cloud provider to use (aws, gcp, azure)"
  type        = string
  validation {
    condition     = contains(["aws", "gcp", "azure"], var.cloud_provider)
    error_message = "Cloud provider must be aws, gcp, or azure."
  }
}

# Container configuration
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
  default     = 512
}

variable "container_memory" {
  description = "Memory for the container in MB"
  type        = number
  default     = 1024
}

variable "min_instances" {
  description = "Minimum number of instances"
  type        = number
  default     = 2
}

variable "max_instances" {
  description = "Maximum number of instances"
  type        = number
  default     = 10
}

# Domain configuration
variable "domain_name" {
  description = "Domain name for the backend API"
  type        = string
}

variable "enable_https" {
  description = "Enable HTTPS"
  type        = bool
  default     = true
}

# Database configuration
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

# Monitoring
variable "enable_monitoring" {
  description = "Enable monitoring and logging"
  type        = bool
  default     = true
}

# Tags
variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

# Secrets
variable "openai_api_key_secret_name" {
  description = "Name of the secret containing OpenAI API key"
  type        = string
  default     = "omi-openai-api-key"
}

variable "deepgram_api_key_secret_name" {
  description = "Name of the secret containing Deepgram API key"
  type        = string
  default     = "omi-deepgram-api-key"
}

variable "pinecone_api_key_secret_name" {
  description = "Name of the secret containing Pinecone API key"
  type        = string
  default     = "omi-pinecone-api-key"
}

variable "firebase_service_account_secret_name" {
  description = "Name of the secret containing Firebase service account JSON"
  type        = string
  default     = "omi-firebase-service-account"
}