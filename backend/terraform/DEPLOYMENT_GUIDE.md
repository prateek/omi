# Omi Backend Terraform Deployment Guide

This guide provides step-by-step instructions for deploying the Omi backend infrastructure using Terraform.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Quick Start](#quick-start)
3. [Detailed Setup](#detailed-setup)
4. [Cloud Provider Specific Setup](#cloud-provider-specific-setup)
5. [Deployment](#deployment)
6. [Post-Deployment](#post-deployment)
7. [Troubleshooting](#troubleshooting)
8. [Cost Optimization](#cost-optimization)

## Prerequisites

### Required Tools

1. **Terraform** (v1.5.0 or later)
   ```bash
   # macOS
   brew install terraform
   
   # Linux
   wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
   unzip terraform_1.5.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   
   # Verify installation
   terraform version
   ```

2. **Docker** (for building container images)
   - Install Docker Desktop from https://www.docker.com/products/docker-desktop

3. **Cloud Provider CLI**
   - **AWS**: `brew install awscli` or download from AWS
   - **GCP**: `brew install google-cloud-sdk`
   - **Azure**: `brew install azure-cli`

### Required Accounts and Access

1. Cloud provider account with appropriate permissions
2. Container registry access (ECR, GCR, or ACR)
3. Domain name (optional, for HTTPS)
4. SSL certificate (optional, for HTTPS)

## Quick Start

1. Clone the repository and navigate to terraform directory:
   ```bash
   cd /workspace/backend/terraform
   ```

2. Choose your environment:
   ```bash
   cd environments/dev
   ```

3. Copy and configure variables:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

4. Set up secrets:
   ```bash
   ../../scripts/setup-secrets.sh
   ```

5. Deploy:
   ```bash
   ../../scripts/deploy.sh -e dev -a apply
   ```

## Detailed Setup

### Step 1: Build and Push Container Image

1. Build the Docker image:
   ```bash
   cd /workspace/backend
   docker build -t omi-backend:latest .
   ```

2. Tag and push to your registry:
   
   **AWS ECR:**
   ```bash
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin $ECR_REPO_URL
   docker tag omi-backend:latest $ECR_REPO_URL:latest
   docker push $ECR_REPO_URL:latest
   ```
   
   **GCP GCR:**
   ```bash
   gcloud auth configure-docker
   docker tag omi-backend:latest gcr.io/$PROJECT_ID/omi-backend:latest
   docker push gcr.io/$PROJECT_ID/omi-backend:latest
   ```

### Step 2: Configure Terraform Variables

Edit `terraform.tfvars` in your environment directory:

```hcl
# Essential Configuration
environment    = "dev"
project_name   = "omi-backend"
cloud_provider = "aws"  # or "gcp", "azure"
region         = "us-east-1"

# Container Configuration
container_image = "your-registry/omi-backend:latest"
container_port  = 8080

# Scaling Configuration
min_instances = 2
max_instances = 10

# Domain Configuration (optional)
domain_name         = "api.yourdomain.com"
enable_https        = true
ssl_certificate_arn = "arn:aws:acm:..."
```

### Step 3: Configure Backend State

Configure remote state storage for team collaboration:

**AWS S3 Backend:**
```hcl
terraform {
  backend "s3" {
    bucket = "your-terraform-state-bucket"
    key    = "omi-backend/dev/terraform.tfstate"
    region = "us-east-1"
    dynamodb_table = "terraform-state-locks"
    encrypt = true
  }
}
```

**GCP GCS Backend:**
```hcl
terraform {
  backend "gcs" {
    bucket = "your-terraform-state-bucket"
    prefix = "omi-backend/dev"
  }
}
```

### Step 4: Set Up Secrets

Use the provided script or manually create secrets:

```bash
# Using the script
../../scripts/setup-secrets.sh

# Or manually for AWS
aws secretsmanager create-secret --name omi-dev-openai-api-key --secret-string "your-api-key"
aws secretsmanager create-secret --name omi-dev-deepgram-api-key --secret-string "your-api-key"
aws secretsmanager create-secret --name omi-dev-pinecone-api-key --secret-string "your-api-key"
```

## Cloud Provider Specific Setup

### AWS Setup

1. **Configure AWS credentials:**
   ```bash
   aws configure
   ```

2. **Create ECR repository:**
   ```bash
   aws ecr create-repository --repository-name omi-backend --region us-east-1
   ```

3. **Request or import SSL certificate in ACM** (if using HTTPS)

4. **Ensure required permissions:**
   - ECS full access
   - VPC full access
   - IAM role creation
   - Secrets Manager access
   - CloudWatch Logs access

### GCP Setup

1. **Authenticate with GCP:**
   ```bash
   gcloud auth login
   gcloud config set project YOUR_PROJECT_ID
   ```

2. **Enable required APIs:**
   ```bash
   gcloud services enable compute.googleapis.com
   gcloud services enable container.googleapis.com
   gcloud services enable secretmanager.googleapis.com
   ```

3. **Create service account** (optional):
   ```bash
   gcloud iam service-accounts create omi-backend-sa
   ```

### Azure Setup

1. **Login to Azure:**
   ```bash
   az login
   az account set --subscription YOUR_SUBSCRIPTION_ID
   ```

2. **Create resource group:**
   ```bash
   az group create --name omi-backend-rg --location eastus
   ```

## Deployment

### Using the Deployment Script

The easiest way to deploy is using the provided script:

```bash
# Plan changes
../../scripts/deploy.sh -e dev -a plan

# Apply changes
../../scripts/deploy.sh -e dev -a apply

# Apply with auto-approve (for CI/CD)
../../scripts/deploy.sh -e dev -a apply -y
```

### Manual Deployment

1. **Initialize Terraform:**
   ```bash
   terraform init
   ```

2. **Validate configuration:**
   ```bash
   terraform validate
   ```

3. **Plan deployment:**
   ```bash
   terraform plan -out=tfplan
   ```

4. **Apply changes:**
   ```bash
   terraform apply tfplan
   ```

## Post-Deployment

### 1. Verify Deployment

After successful deployment, Terraform will output important information:

```bash
terraform output

# Example output:
backend_url = "http://omi-backend-alb-123456.us-east-1.elb.amazonaws.com"
```

### 2. Test the Backend

```bash
# Health check
curl http://your-backend-url/health

# API test (replace with actual endpoint)
curl -H "Authorization: Bearer your-admin-key" http://your-backend-url/api/v1/status
```

### 3. Configure DNS (if using custom domain)

1. Get the load balancer DNS from Terraform output
2. Create a CNAME record pointing your domain to the load balancer

### 4. Monitor Logs

**AWS CloudWatch:**
```bash
aws logs tail /ecs/omi-backend-dev --follow
```

**GCP Cloud Logging:**
```bash
gcloud logging read "resource.type=k8s_container" --limit 50
```

### 5. Set Up Monitoring

Consider setting up:
- Application Performance Monitoring (APM)
- Log aggregation
- Alerting rules
- Dashboards

## Troubleshooting

### Common Issues

1. **Container fails to start:**
   - Check logs for missing environment variables
   - Verify secrets are properly configured
   - Ensure the container image exists and is accessible

2. **Cannot access the backend:**
   - Check security group rules
   - Verify load balancer health checks
   - Ensure the container is listening on the correct port

3. **Terraform state lock error:**
   - Someone else might be running Terraform
   - Manually release the lock if needed

4. **Out of memory errors:**
   - Increase container_memory in terraform.tfvars
   - Check for memory leaks in the application

### Debug Commands

```bash
# AWS ECS
aws ecs describe-services --cluster omi-backend-dev --services omi-backend-dev
aws ecs describe-tasks --cluster omi-backend-dev --tasks TASK_ARN

# GKE
kubectl get pods -l app=omi-backend
kubectl logs -l app=omi-backend
kubectl describe pod POD_NAME

# General Terraform
terraform show
terraform state list
terraform state show MODULE.RESOURCE
```

## Cost Optimization

### Development Environment

1. Use spot instances (AWS) or preemptible nodes (GCP)
2. Set min_instances = 1
3. Use smaller instance types
4. Disable multi-AZ deployments
5. Use single NAT gateway

### Production Environment

1. Use reserved instances for predictable workloads
2. Enable auto-scaling based on metrics
3. Use appropriate instance types for your workload
4. Consider using ARM-based instances (Graviton on AWS)
5. Monitor and optimize based on actual usage

### Cost Monitoring

Set up cost alerts and budgets:

```bash
# AWS
aws budgets create-budget --account-id YOUR_ACCOUNT_ID --budget file://budget.json

# GCP
gcloud billing budgets create --billing-account=BILLING_ACCOUNT_ID --display-name="Omi Backend Budget"
```

## Cleanup

To destroy all resources:

```bash
# Be very careful with this command!
../../scripts/deploy.sh -e dev -a destroy

# For production, requires confirmation
../../scripts/deploy.sh -e prod -a destroy
```

## Next Steps

1. Set up CI/CD pipeline for automated deployments
2. Configure backup and disaster recovery
3. Implement infrastructure monitoring
4. Set up log retention policies
5. Configure auto-scaling policies
6. Review and tighten security groups

## Support

For issues or questions:
1. Check the Terraform logs
2. Review cloud provider documentation
3. Consult the Omi community on Discord
4. Check the GitHub issues