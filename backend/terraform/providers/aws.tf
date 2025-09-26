# AWS Provider Configuration

provider "aws" {
  region = var.region

  default_tags {
    tags = merge(
      var.tags,
      {
        Environment = var.environment
        Project     = var.project_name
        ManagedBy   = "Terraform"
      }
    )
  }
}

# AWS-specific variables
variable "aws_vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "aws_availability_zones" {
  description = "Availability zones to use"
  type        = list(string)
  default     = []
}

variable "aws_certificate_arn" {
  description = "ARN of the SSL certificate in ACM"
  type        = string
  default     = ""
}

variable "aws_ecs_task_execution_role_arn" {
  description = "ARN of the ECS task execution role"
  type        = string
  default     = ""
}

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

# Locals for AWS
locals {
  aws_availability_zones = length(var.aws_availability_zones) > 0 ? var.aws_availability_zones : data.aws_availability_zones.available.names
  aws_account_id         = data.aws_caller_identity.current.account_id
  aws_region            = data.aws_region.current.name
}