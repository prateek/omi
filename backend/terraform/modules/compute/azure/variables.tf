variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "resource_group_name" {
  description = "Azure resource group name"
  type        = string
}

variable "location" {
  description = "Azure location"
  type        = string
}

variable "vnet_id" {
  description = "VNet ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs"
  type        = list(string)
}

variable "container_image" {
  description = "Docker image for the backend"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
}

variable "container_cpu" {
  description = "CPU units for the container (millicores)"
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
}

variable "environment_variables" {
  description = "Environment variables for the container"
  type        = map(string)
}

variable "secrets" {
  description = "Secrets to inject into the container"
  type        = map(string)
}

variable "enable_https" {
  description = "Enable HTTPS"
  type        = bool
}

variable "ssl_certificate_name" {
  description = "Name of SSL certificate"
  type        = string
}

variable "domain_name" {
  description = "Domain name for the backend"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}