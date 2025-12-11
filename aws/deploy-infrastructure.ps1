#!/usr/bin/env pwsh
# BioPay AWS Deployment Script
# This script automates the deployment of BioPay infrastructure to AWS

param(
    [Parameter(Mandatory=$false)]
    [string]$Environment = "biopay-production",
    
    [Parameter(Mandatory=$false)]
    [string]$Region = "ap-southeast-1",
    
    [Parameter(Mandatory=$false)]
    [string]$KeyPairName = "biopay-key",
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipConfirmation
)

# Color output functions
function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error { Write-Host $args -ForegroundColor Red }

# Banner
Write-Host @"
╔══════════════════════════════════════════════════════════╗
║           BioPay AWS Deployment Script                  ║
║                                                          ║
║   This script will deploy the complete BioPay           ║
║   infrastructure to AWS Free Tier                       ║
╚══════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

Write-Info "`nDeployment Configuration:"
Write-Info "  Environment: $Environment"
Write-Info "  Region: $Region"
Write-Info "  Key Pair: $KeyPairName"
Write-Info ""

if (-not $SkipConfirmation) {
    $confirm = Read-Host "Do you want to proceed? (yes/no)"
    if ($confirm -ne "yes") {
        Write-Warning "Deployment cancelled."
        exit 0
    }
}

# Verify AWS CLI is installed
Write-Info "`n[1/6] Verifying AWS CLI installation..."
try {
    $awsVersion = aws --version
    Write-Success "✓ AWS CLI is installed: $awsVersion"
} catch {
    Write-Error "✗ AWS CLI is not installed. Please install it first."
    Write-Info "Download from: https://aws.amazon.com/cli/"
    exit 1
}

# Verify AWS credentials
Write-Info "`n[2/6] Verifying AWS credentials..."
try {
    $identity = aws sts get-caller-identity --output json | ConvertFrom-Json
    Write-Success "✓ AWS credentials configured"
    Write-Info "  Account: $($identity.Account)"
    Write-Info "  User: $($identity.Arn)"
} catch {
    Write-Error "✗ AWS credentials not configured. Run 'aws configure' first."
    exit 1
}

# Check if key pair exists
Write-Info "`n[3/6] Checking EC2 key pair..."
try {
    aws ec2 describe-key-pairs --key-names $KeyPairName --region $Region --output json 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Success "✓ Key pair '$KeyPairName' exists"
    } else {
        throw "Key pair not found"
    }
} catch {
    Write-Warning "Key pair '$KeyPairName' not found. Creating it..."
    aws ec2 create-key-pair --key-name $KeyPairName --region $Region --query 'KeyMaterial' --output text | Out-File -FilePath "$KeyPairName.pem" -Encoding ascii
    Write-Success "✓ Key pair created and saved to $KeyPairName.pem"
    Write-Warning "IMPORTANT: Keep this file secure! You'll need it to SSH into your EC2 instance."
}

# Deploy VPC and Network
Write-Info "`n[4/6] Deploying VPC and network infrastructure..."
Write-Info "This will create: VPC, 2 Public Subnets, Internet Gateway, Security Group"

$stackName = "$Environment-network"

# Check if stack exists
try {
    $stackStatus = aws cloudformation describe-stacks --stack-name $stackName --region $Region --query 'Stacks[0].StackStatus' --output text 2>&1
    if ($LASTEXITCODE -eq 0 -and ($stackStatus -eq "CREATE_COMPLETE" -or $stackStatus -eq "UPDATE_COMPLETE")) {
        Write-Success "✓ Network infrastructure already exists (Status: $stackStatus)"
    } else {
        throw "Stack needs to be created"
    }
} catch {
    aws cloudformation create-stack `
        --stack-name $stackName `
        --template-body file://cloudformation/01-vpc-network.yml `
        --parameters ParameterKey=EnvironmentName,ParameterValue=$Environment `
        --capabilities CAPABILITY_NAMED_IAM `
        --region $Region

    Write-Info "Waiting for network stack to complete (this may take 5-10 minutes)..."
    aws cloudformation wait stack-create-complete --stack-name $stackName --region $Region

    if ($LASTEXITCODE -eq 0) {
        Write-Success "✓ Network infrastructure deployed successfully"
    } else {
        Write-Error "✗ Network deployment failed"
        exit 1
    }
}

# Deploy ECR Repositories
Write-Info "`n[5/6] Creating ECR repositories for Docker images..."

$stackName = "$Environment-ecr"

# Check if stack exists
try {
    $stackStatus = aws cloudformation describe-stacks --stack-name $stackName --region $Region --query 'Stacks[0].StackStatus' --output text 2>&1
    if ($LASTEXITCODE -eq 0 -and ($stackStatus -eq "CREATE_COMPLETE" -or $stackStatus -eq "UPDATE_COMPLETE")) {
        Write-Success "✓ ECR repositories already exist (Status: $stackStatus)"
    } else {
        throw "Stack needs to be created"
    }
} catch {
    aws cloudformation create-stack `
        --stack-name $stackName `
        --template-body file://cloudformation/05-ecr.yml `
        --parameters ParameterKey=EnvironmentName,ParameterValue=$Environment `
        --region $Region

    aws cloudformation wait stack-create-complete --stack-name $stackName --region $Region

    if ($LASTEXITCODE -eq 0) {
        Write-Success "✓ ECR repositories created"
    } else {
        Write-Error "✗ ECR deployment failed"
        exit 1
    }
}

# Deploy EC2 Compute
Write-Info "`n[6/6] Deploying EC2 application server (with PostgreSQL database)..."

$stackName = "$Environment-compute"

# Check if stack exists
try {
    $stackStatus = aws cloudformation describe-stacks --stack-name $stackName --region $Region --query 'Stacks[0].StackStatus' --output text 2>&1
    if ($LASTEXITCODE -eq 0 -and ($stackStatus -eq "CREATE_COMPLETE" -or $stackStatus -eq "UPDATE_COMPLETE")) {
        Write-Success "✓ EC2 application server already exists (Status: $stackStatus)"
        
        # Get instance ID and IP
        $outputs = aws cloudformation describe-stacks --stack-name $stackName --region $Region --query 'Stacks[0].Outputs' | ConvertFrom-Json
        $instanceId = ($outputs | Where-Object { $_.OutputKey -eq "ApplicationServerInstanceId" }).OutputValue
        $ec2PublicIp = aws ec2 describe-instances --instance-ids $instanceId --region $Region --query 'Reservations[0].Instances[0].PublicIpAddress' --output text
        Write-Info "  Instance ID: $instanceId"
        Write-Info "  Public IP: $ec2PublicIp"
    } else {
        throw "Stack needs to be created"
    }
} catch {
    aws cloudformation create-stack `
        --stack-name $stackName `
        --template-body file://cloudformation/03-ec2-compute.yml `
        --parameters "ParameterKey=EnvironmentName,ParameterValue=$Environment" "ParameterKey=KeyPairName,ParameterValue=$KeyPairName" `
        --capabilities CAPABILITY_NAMED_IAM `
        --region $Region

    Write-Info "Waiting for compute stack to complete (this may take 5-10 minutes)..."
    aws cloudformation wait stack-create-complete --stack-name $stackName --region $Region

    if ($LASTEXITCODE -eq 0) {
        Write-Success "✓ EC2 application server deployed"
        
        # Get instance ID
        $outputs = aws cloudformation describe-stacks --stack-name $stackName --region $Region --query 'Stacks[0].Outputs' | ConvertFrom-Json
        $instanceId = ($outputs | Where-Object { $_.OutputKey -eq "ApplicationServerInstanceId" }).OutputValue
        Write-Info "  Instance ID: $instanceId"
        
        # Get EC2 public IP
        $ec2PublicIp = aws ec2 describe-instances --instance-ids $instanceId --region $Region --query 'Reservations[0].Instances[0].PublicIpAddress' --output text
        Write-Info "  Public IP: $ec2PublicIp"
    } else {
        Write-Error "✗ EC2 deployment failed"
        exit 1
    }
}

# Summary
Write-Success "`n╔══════════════════════════════════════════════════════════╗"
Write-Success "║           Deployment Completed Successfully!            ║"
Write-Success "╚══════════════════════════════════════════════════════════╝"

Write-Info "`nNext Steps:"
Write-Info "1. Add the following to GitHub Secrets:"
Write-Info "   - APP_SERVER_INSTANCE_ID: $instanceId"
Write-Info "   - VITE_API_URL: http://$ec2PublicIp:8080/api/v1"
Write-Info ""
Write-Info "2. SSH into EC2 and configure .env file:"
Write-Info "   ssh -i $KeyPairName.pem ec2-user@$ec2PublicIp"
Write-Info "   cd /opt/biopay"
Write-Info "   sudo nano .env"
Write-Info ""
Write-Info "3. Build and push Docker images (see DEPLOYMENT_STEPS.md)"
Write-Info ""
Write-Info "4. Access your services:"
Write-Info "   - Payment API: http://$ec2PublicIp:8080/api/v1/swagger-ui.html"
Write-Info "   - Biometric API: http://$ec2PublicIp:8001/docs"
Write-Info "   - Admin Panel: http://$ec2PublicIp:3000"
Write-Info "   - Blockchain Dashboard: http://$ec2PublicIp:3002"
Write-Info ""

# Save deployment info
$deploymentInfo = @{
    Environment = $Environment
    Region = $Region
    Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    InstanceId = $instanceId
    EC2PublicIP = $ec2PublicIp
}

$deploymentInfo | ConvertTo-Json | Out-File -FilePath "deployment-info.json"
Write-Info "Deployment information saved to: deployment-info.json"
