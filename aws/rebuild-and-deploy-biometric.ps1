# Rebuild and Deploy Biometric Service
# This script rebuilds the biometric service with the CORS fix and deploys it to AWS

param(
    [Parameter(Mandatory=$true)]
    [string]$AWSRegion,
    
    [Parameter(Mandatory=$true)]
    [string]$AWSAccountId,
    
    [Parameter(Mandatory=$true)]
    [string]$EC2Host
)

$ErrorActionPreference = "Stop"

Write-Host "================================" -ForegroundColor Cyan
Write-Host "BioPay Biometric Service Rebuild & Deploy" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Navigate to biometric service directory
$BiometricServicePath = Join-Path $PSScriptRoot "..\backend\biometric-service"
Set-Location $BiometricServicePath

Write-Host "[1/5] Building Docker image..." -ForegroundColor Yellow
docker build -t biopay/biometric-service:latest .

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker build failed" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Build successful" -ForegroundColor Green
Write-Host ""

# Tag for ECR
$ECRRepo = "$AWSAccountId.dkr.ecr.$AWSRegion.amazonaws.com/biopay/biometric-service"
Write-Host "[2/5] Tagging image for ECR..." -ForegroundColor Yellow
docker tag biopay/biometric-service:latest "${ECRRepo}:latest"

Write-Host "✓ Tagged as ${ECRRepo}:latest" -ForegroundColor Green
Write-Host ""

# Login to ECR
Write-Host "[3/5] Logging in to ECR..." -ForegroundColor Yellow
aws ecr get-login-password --region $AWSRegion | docker login --username AWS --password-stdin "$AWSAccountId.dkr.ecr.$AWSRegion.amazonaws.com"

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ ECR login failed" -ForegroundColor Red
    exit 1
}

Write-Host "✓ ECR login successful" -ForegroundColor Green
Write-Host ""

# Push to ECR
Write-Host "[4/5] Pushing image to ECR..." -ForegroundColor Yellow
docker push "${ECRRepo}:latest"

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Push to ECR failed" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Push successful" -ForegroundColor Green
Write-Host ""

# Deploy to EC2
Write-Host "[5/5] Deploying to EC2..." -ForegroundColor Yellow
Write-Host "Connecting to EC2 instance: $EC2Host" -ForegroundColor Cyan

# SSH commands to pull new image and restart service
$SSHCommands = @"
cd /opt/biopay
echo 'Pulling latest biometric service image...'
aws ecr get-login-password --region $AWSRegion | docker login --username AWS --password-stdin $AWSAccountId.dkr.ecr.$AWSRegion.amazonaws.com
docker pull ${ECRRepo}:latest
echo 'Stopping biometric service...'
docker-compose stop biometric-service
docker-compose rm -f biometric-service
echo 'Starting biometric service with new image...'
docker-compose up -d biometric-service
echo 'Waiting for service to start...'
sleep 5
docker ps | grep biometric
echo 'Checking logs...'
docker logs biometric-service --tail 50
"@

ssh -i ~/.ssh/biopay-key.pem ec2-user@$EC2Host $SSHCommands

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Deployment to EC2 failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "✓ Deployment Complete!" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""
Write-Host "Check service status with:" -ForegroundColor Yellow
Write-Host "  ssh -i ~/.ssh/biopay-key.pem ec2-user@$EC2Host 'docker ps'" -ForegroundColor Cyan
Write-Host "  ssh -i ~/.ssh/biopay-key.pem ec2-user@$EC2Host 'docker logs biometric-service'" -ForegroundColor Cyan
