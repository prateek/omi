#!/bin/bash

# Omi Backend Terraform Deployment Script
# This script helps deploy the Omi backend infrastructure

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values
ENVIRONMENT="dev"
ACTION="plan"
AUTO_APPROVE=""

# Function to print colored output
print_color() {
    color=$1
    message=$2
    echo -e "${color}${message}${NC}"
}

# Function to print usage
usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  -e, --environment ENV    Environment to deploy (dev/staging/prod) [default: dev]"
    echo "  -a, --action ACTION      Terraform action (plan/apply/destroy) [default: plan]"
    echo "  -y, --yes               Auto-approve Terraform changes"
    echo "  -h, --help              Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 -e dev -a plan                    # Plan dev environment"
    echo "  $0 -e prod -a apply -y               # Apply prod environment with auto-approve"
    echo "  $0 -e staging -a destroy             # Destroy staging environment"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -e|--environment)
            ENVIRONMENT="$2"
            shift 2
            ;;
        -a|--action)
            ACTION="$2"
            shift 2
            ;;
        -y|--yes)
            AUTO_APPROVE="-auto-approve"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            usage
            exit 1
            ;;
    esac
done

# Validate environment
if [[ ! "$ENVIRONMENT" =~ ^(dev|staging|prod)$ ]]; then
    print_color $RED "Error: Invalid environment '$ENVIRONMENT'. Must be dev, staging, or prod."
    exit 1
fi

# Validate action
if [[ ! "$ACTION" =~ ^(plan|apply|destroy)$ ]]; then
    print_color $RED "Error: Invalid action '$ACTION'. Must be plan, apply, or destroy."
    exit 1
fi

# Get the script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
TERRAFORM_DIR="$SCRIPT_DIR/../environments/$ENVIRONMENT"

# Check if environment directory exists
if [ ! -d "$TERRAFORM_DIR" ]; then
    print_color $RED "Error: Environment directory '$TERRAFORM_DIR' does not exist."
    exit 1
fi

# Change to environment directory
cd "$TERRAFORM_DIR"

print_color $GREEN "=== Omi Backend Terraform Deployment ==="
print_color $YELLOW "Environment: $ENVIRONMENT"
print_color $YELLOW "Action: $ACTION"
print_color $YELLOW "Directory: $TERRAFORM_DIR"
echo ""

# Check if terraform.tfvars exists
if [ ! -f "terraform.tfvars" ]; then
    print_color $YELLOW "Warning: terraform.tfvars not found."
    
    if [ -f "terraform.tfvars.example" ]; then
        print_color $YELLOW "Found terraform.tfvars.example. Would you like to copy it? (y/n)"
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            cp terraform.tfvars.example terraform.tfvars
            print_color $GREEN "Created terraform.tfvars from example."
            print_color $YELLOW "Please edit terraform.tfvars with your values before proceeding."
            exit 0
        fi
    else
        print_color $RED "Error: No terraform.tfvars or terraform.tfvars.example found."
        exit 1
    fi
fi

# Initialize Terraform
print_color $GREEN "Initializing Terraform..."
terraform init

# Validate configuration
print_color $GREEN "Validating Terraform configuration..."
terraform validate

# Format check
print_color $GREEN "Checking Terraform formatting..."
terraform fmt -check || {
    print_color $YELLOW "Warning: Terraform files are not properly formatted."
    print_color $YELLOW "Run 'terraform fmt' to fix formatting."
}

# Execute the requested action
case $ACTION in
    plan)
        print_color $GREEN "Planning Terraform changes..."
        terraform plan -out=tfplan
        print_color $GREEN "Plan complete. Review the changes above."
        print_color $YELLOW "To apply these changes, run: $0 -e $ENVIRONMENT -a apply"
        ;;
    apply)
        if [ -f "tfplan" ] && [ -z "$AUTO_APPROVE" ]; then
            print_color $YELLOW "Found existing plan file. Would you like to use it? (y/n)"
            read -r response
            if [[ "$response" =~ ^[Yy]$ ]]; then
                print_color $GREEN "Applying Terraform changes from plan..."
                terraform apply tfplan
            else
                print_color $GREEN "Creating new plan and applying..."
                terraform apply $AUTO_APPROVE
            fi
        else
            print_color $GREEN "Applying Terraform changes..."
            terraform apply $AUTO_APPROVE
        fi
        
        # Show outputs after successful apply
        if [ $? -eq 0 ]; then
            print_color $GREEN "Deployment successful! Here are the outputs:"
            terraform output
        fi
        ;;
    destroy)
        if [ "$ENVIRONMENT" == "prod" ] && [ -z "$AUTO_APPROVE" ]; then
            print_color $RED "WARNING: You are about to destroy the PRODUCTION environment!"
            print_color $RED "Type 'destroy-prod' to confirm:"
            read -r confirm
            if [ "$confirm" != "destroy-prod" ]; then
                print_color $YELLOW "Destruction cancelled."
                exit 0
            fi
        fi
        
        print_color $RED "Destroying Terraform resources..."
        terraform destroy $AUTO_APPROVE
        ;;
esac

print_color $GREEN "Done!"