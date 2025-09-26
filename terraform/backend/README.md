# Omi Backend - Terraform (AWS ECS Fargate)

This Terraform stack deploys the backend container (listening on port 8080) to AWS ECS on Fargate, fronted by an Application Load Balancer. It assumes an image pushed to ECR and uses the default VPC by default.

## Prerequisites
- Terraform >= 1.5
- AWS account and credentials configured (e.g., `aws configure`)
- Docker for building the image

## Build and Push Image
Use the helper script to build and push an image to ECR, then pass the resulting ECR image URI to Terraform as `container_image`.

```bash
# From repo root
./scripts/ecr_build_push_backend.sh
```

The script will print the ECR image URI, something like:
`<account-id>.dkr.ecr.<region>.amazonaws.com/omi-backend:latest`

## Usage
```bash
cd terraform/backend

# Initialize providers
terraform init

# Optional: customize variables
# Create a terraform.tfvars with your values, for example:
cat > terraform.tfvars <<'EOF'
project_name    = "omi-backend"
aws_region      = "us-east-1"
container_image = "<account-id>.dkr.ecr.us-east-1.amazonaws.com/omi-backend:latest"
# env_vars = {
#   ADMIN_KEY = "change-me"
# }
EOF

# Plan and apply
terraform plan
terraform apply -auto-approve
```

## Variables
- `project_name`: Name prefix for resources (default `omi-backend`)
- `aws_region`: AWS region (default `us-east-1`)
- `container_image`: ECR image URI (required)
- `container_port`: Container port (default `8080`)
- `cpu`: Fargate CPU (default `512`)
- `memory`: Fargate memory in MiB (default `1024`)
- `desired_count`: Number of tasks (default `1`)
- `env_vars`: Map of environment variables for the container
- `vpc_id`: Existing VPC ID (optional; default VPC used if empty)
- `public_subnet_ids`: Public subnets (optional; default VPC public subnets used if empty)
- `health_check_path`: ALB health path (default `/docs`)
- `allow_ingress_cidrs`: Allowed CIDRs for ALB (default `["0.0.0.0/0"]`)

## Outputs
- `alb_dns_name`: Public DNS of the ALB
- `service_name`: ECS service name
- `cluster_name`: ECS cluster name

## Destroy
```bash
terraform destroy -auto-approve
```