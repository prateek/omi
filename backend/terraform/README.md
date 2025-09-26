# Omi Backend Terraform Infrastructure

This directory contains Terraform configurations for deploying the Omi backend infrastructure across multiple cloud providers.

## Directory Structure

```
terraform/
├── modules/                 # Reusable Terraform modules
│   ├── networking/         # VPC, subnets, security groups
│   ├── compute/            # ECS/GKE/AKS container orchestration
│   ├── database/           # Redis, vector DB, and other data stores
│   ├── secrets/            # Secrets management
│   └── monitoring/         # Monitoring and logging setup
├── environments/           # Environment-specific configurations
│   ├── dev/               # Development environment
│   ├── staging/           # Staging environment
│   └── prod/              # Production environment
└── scripts/               # Deployment and utility scripts
```

## Prerequisites

1. **Terraform**: Install Terraform v1.5.0 or later
   ```bash
   # macOS
   brew install terraform
   
   # Linux
   wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
   unzip terraform_1.5.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```

2. **Cloud Provider CLI Tools**:
   - **AWS**: AWS CLI configured with appropriate credentials
   - **GCP**: Google Cloud SDK with authenticated account
   - **Azure**: Azure CLI with authenticated account

3. **Backend State Storage**: Configure remote state storage (S3, GCS, or Azure Storage)

## Quick Start

### 1. Choose Your Cloud Provider

Navigate to the appropriate environment directory:
```bash
cd environments/dev
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Configure Variables

Copy the example variables file and update with your values:
```bash
cp terraform.tfvars.example terraform.tfvars
```

### 4. Plan the Deployment

```bash
terraform plan
```

### 5. Apply the Configuration

```bash
terraform apply
```

## Module Usage

### Networking Module
Creates the base network infrastructure including VPC, subnets, and security groups.

```hcl
module "networking" {
  source = "../../modules/networking"
  
  environment = var.environment
  vpc_cidr    = var.vpc_cidr
  region      = var.region
}
```

### Compute Module
Deploys the containerized backend application using the appropriate service (ECS/GKE/AKS).

```hcl
module "compute" {
  source = "../../modules/compute"
  
  environment    = var.environment
  vpc_id         = module.networking.vpc_id
  subnet_ids     = module.networking.private_subnet_ids
  container_image = var.container_image
}
```

### Database Module
Sets up Redis, vector databases, and other data stores.

```hcl
module "database" {
  source = "../../modules/database"
  
  environment = var.environment
  vpc_id      = module.networking.vpc_id
  subnet_ids  = module.networking.private_subnet_ids
}
```

## Environment Variables

Each environment requires the following variables:

- `environment`: Environment name (dev/staging/prod)
- `region`: Cloud provider region
- `project_name`: Project identifier
- `container_image`: Docker image for the backend
- `domain_name`: Domain for the backend API
- `ssl_certificate_arn`: SSL certificate ARN (AWS) or resource ID

## Secrets Management

Sensitive values should be stored in your cloud provider's secrets management service:
- AWS: AWS Secrets Manager or Parameter Store
- GCP: Google Secret Manager
- Azure: Azure Key Vault

## Monitoring

The infrastructure includes:
- Application logs forwarding
- Metrics collection
- Health checks and alerting
- Distributed tracing support

## Cost Optimization

- Use spot instances for development environments
- Enable auto-scaling based on metrics
- Review and adjust resource allocations regularly
- Use reserved instances for production workloads

## Troubleshooting

### Common Issues

1. **State Lock Error**: Ensure only one person is running Terraform at a time
2. **Permission Denied**: Check IAM roles and permissions
3. **Resource Limits**: Request quota increases if needed

## Contributing

When adding new infrastructure:
1. Create modules for reusable components
2. Use consistent naming conventions
3. Document all variables and outputs
4. Test in development before production