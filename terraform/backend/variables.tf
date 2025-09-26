variable "project_name" {
  description = "Name prefix for resources"
  type        = string
  default     = "omi-backend"
}

variable "aws_region" {
  description = "AWS region to deploy to"
  type        = string
  default     = "us-east-1"
}

variable "container_image" {
  description = "Container image URI (ECR) for the backend"
  type        = string
}

variable "container_port" {
  description = "Application port exposed by the container"
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "Fargate task CPU units"
  type        = number
  default     = 512
}

variable "memory" {
  description = "Fargate task memory (MiB)"
  type        = number
  default     = 1024
}

variable "desired_count" {
  description = "Number of ECS tasks to run"
  type        = number
  default     = 1
}

variable "env_vars" {
  description = "Environment variables for the container"
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "Existing VPC ID. If not provided, default VPC is used"
  type        = string
  default     = ""
}

variable "public_subnet_ids" {
  description = "Public subnet IDs. If empty, default VPC public subnets are used"
  type        = list(string)
  default     = []
}

variable "health_check_path" {
  description = "Health check path for ALB target group"
  type        = string
  default     = "/docs"
}

variable "allow_ingress_cidrs" {
  description = "CIDR blocks allowed to access the ALB"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

