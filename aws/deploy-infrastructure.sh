#!/bin/bash
# BioPay AWS Deployment Script for Linux/macOS
# This script automates the deployment of BioPay infrastructure to AWS

set -e

# Configuration
ENVIRONMENT="${1:-biopay-production}"
REGION="${2:-ap-southeast-1}"
KEY_PAIR_NAME="${3:-biopay-key}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Functions
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_info() { echo -e "${CYAN}$1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }

# Banner
cat << "EOF"
╔══════════════════════════════════════════════════════════╗
║           BioPay AWS Deployment Script                  ║
║                                                          ║
║   This script will deploy the complete BioPay           ║
║   infrastructure to AWS Free Tier                       ║
╚══════════════════════════════════════════════════════════╝
EOF

print_info "\nDeployment Configuration:"
print_info "  Environment: $ENVIRONMENT"
print_info "  Region: $REGION"
print_info "  Key Pair: $KEY_PAIR_NAME"
print_info ""

read -p "Do you want to proceed? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
    print_warning "Deployment cancelled."
    exit 0
fi

# Verify AWS CLI
print_info "\n[1/8] Verifying AWS CLI installation..."
if command -v aws &> /dev/null; then
    print_success "AWS CLI is installed: $(aws --version)"
else
    print_error "AWS CLI is not installed. Please install it first."
    exit 1
fi

# Verify AWS credentials
print_info "\n[2/8] Verifying AWS credentials..."
if aws sts get-caller-identity &> /dev/null; then
    ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
    print_success "AWS credentials configured"
    print_info "  Account: $ACCOUNT"
else
    print_error "AWS credentials not configured. Run 'aws configure' first."
    exit 1
fi

# Check key pair
print_info "\n[3/8] Checking EC2 key pair..."
if aws ec2 describe-key-pairs --key-names $KEY_PAIR_NAME --region $REGION &> /dev/null; then
    print_success "Key pair '$KEY_PAIR_NAME' exists"
else
    print_warning "Key pair '$KEY_PAIR_NAME' not found. Creating it..."
    aws ec2 create-key-pair --key-name $KEY_PAIR_NAME --region $REGION --query 'KeyMaterial' --output text > $KEY_PAIR_NAME.pem
    chmod 400 $KEY_PAIR_NAME.pem
    print_success "Key pair created and saved to $KEY_PAIR_NAME.pem"
    print_warning "IMPORTANT: Keep this file secure!"
fi

# Deploy VPC
print_info "\n[4/8] Deploying VPC and network infrastructure..."
STACK_NAME="$ENVIRONMENT-network"
aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://aws/cloudformation/01-vpc-network.yml \
    --parameters ParameterKey=EnvironmentName,ParameterValue=$ENVIRONMENT \
    --capabilities CAPABILITY_NAMED_IAM \
    --region $REGION

print_info "Waiting for network stack to complete..."
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
print_success "Network infrastructure deployed"

# Deploy ECR
print_info "\n[5/8] Creating ECR repositories..."
STACK_NAME="$ENVIRONMENT-ecr"
aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://aws/cloudformation/05-ecr.yml \
    --parameters ParameterKey=EnvironmentName,ParameterValue=$ENVIRONMENT \
    --region $REGION

aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
print_success "ECR repositories created"

# Deploy Databases
print_info "\n[6/8] Setting up database infrastructure..."
read -sp "Enter PostgreSQL master password: " DB_PASSWORD
echo
read -sp "Enter MongoDB master password: " MONGO_PASSWORD
echo

STACK_NAME="$ENVIRONMENT-databases"
aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://aws/cloudformation/02-databases.yml \
    --parameters \
        ParameterKey=EnvironmentName,ParameterValue=$ENVIRONMENT \
        ParameterKey=DBMasterUsername,ParameterValue=biopay \
        ParameterKey=DBMasterPassword,ParameterValue=$DB_PASSWORD \
        ParameterKey=MongoMasterUsername,ParameterValue=biopay \
        ParameterKey=MongoMasterPassword,ParameterValue=$MONGO_PASSWORD \
    --region $REGION

print_info "Waiting for database stack to complete..."
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
print_success "Database infrastructure deployed"

# Deploy EC2
print_info "\n[7/8] Deploying EC2 application server..."
STACK_NAME="$ENVIRONMENT-compute"
aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://aws/cloudformation/03-ec2-compute.yml \
    --parameters \
        ParameterKey=EnvironmentName,ParameterValue=$ENVIRONMENT \
        ParameterKey=KeyPairName,ParameterValue=$KEY_PAIR_NAME \
    --capabilities CAPABILITY_NAMED_IAM \
    --region $REGION

print_info "Waiting for compute stack to complete..."
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
print_success "EC2 application server deployed"

INSTANCE_ID=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`ApplicationServerInstanceId`].OutputValue' --output text)
print_info "  Instance ID: $INSTANCE_ID"

# Deploy ALB
print_info "\n[8/8] Deploying Application Load Balancer..."
STACK_NAME="$ENVIRONMENT-alb"
aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://aws/cloudformation/04-alb.yml \
    --parameters ParameterKey=EnvironmentName,ParameterValue=$ENVIRONMENT \
    --region $REGION

print_info "Waiting for ALB stack to complete..."
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
print_success "Application Load Balancer deployed"

ALB_DNS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`ALBDNSName`].OutputValue' --output text)
print_info "  ALB DNS: http://$ALB_DNS"

# Summary
print_success "\n╔══════════════════════════════════════════════════════════╗"
print_success "║           Deployment Completed Successfully!            ║"
print_success "╚══════════════════════════════════════════════════════════╝"

print_info "\nNext Steps:"
print_info "1. Add to GitHub Secrets:"
print_info "   - APP_SERVER_INSTANCE_ID: $INSTANCE_ID"
print_info "   - VITE_API_URL: http://$ALB_DNS"
print_info ""
print_info "2. See AWS_DEPLOYMENT_GUIDE.md for next steps"

# Save deployment info
cat > deployment-info.json << EOF
{
  "environment": "$ENVIRONMENT",
  "region": "$REGION",
  "timestamp": "$(date)",
  "instanceId": "$INSTANCE_ID",
  "albDns": "$ALB_DNS"
}
EOF

print_info "\nDeployment information saved to: deployment-info.json"
