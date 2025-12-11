# BioPay System - Simple Deployment Guide

## 📋 Quick Overview

This guide will walk you through deploying the BioPay system to AWS step by step. You'll deploy everything to **public subnets** to save costs (no NAT Gateway needed).

### What You'll Deploy
- **5 Services**: Payment Service, Biometric Service, Onchain Relay, Admin Panel, Blockchain Dashboard
- **2 Databases**: PostgreSQL (RDS) and MongoDB (Docker container)
- **Load Balancer**: AWS Application Load Balancer for routing

### Estimated Time
- **First-time setup**: 45-60 minutes
- **Subsequent deployments**: 5-10 minutes (automated)

### Cost
- **Year 1 (Free Tier)**: $0/month ✅
- **Year 2+**: ~$50/month

---

## 🎯 Step 1: Prerequisites (15 minutes)

### 1.1 AWS Account Setup

```powershell
# Install AWS CLI (if not installed)
# Download from: https://awscli.amazonaws.com/AWSCLIV2.msi

# Verify installation
aws --version

# Configure AWS credentials
aws configure
# Enter:
# - AWS Access Key ID: [Get from AWS Console → IAM → Security credentials]
# - AWS Secret Access Key: [From same place]
# - Default region: us-east-1
# - Default output format: json
```

### 1.2 Create SSH Key Pair

```powershell
# Create key pair for EC2 access
aws ec2 create-key-pair --key-name biopay-key --query 'KeyMaterial' --output text | Out-File -FilePath biopay-key.pem -Encoding ASCII

# Note: Save this file securely - you'll need it to SSH into your server
```

### 1.3 Install Docker (Local Testing)

Download and install Docker Desktop from: https://www.docker.com/products/docker-desktop/

---

## 🔐 Step 2: Environment Variables Setup (10 minutes)

### 2.1 Local Development (.env file)

Create a `.env` file in the project root:

```bash
# Database Configuration
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=biopay
POSTGRES_USER=biopay
POSTGRES_PASSWORD=your_secure_password_here

MONGODB_HOST=localhost
MONGODB_PORT=27017
MONGODB_DATABASE=biopay_biometric
MONGODB_USER=biopay
MONGODB_PASSWORD=your_secure_mongo_password_here

# Application Secrets
JWT_SECRET=your_jwt_secret_minimum_32_characters_long_here
JWT_EXPIRATION=86400000

# Banking API (External Service)
BANKING_API_URL=https://your-banking-api.com
BANKING_API_KEY=your_banking_api_key_here

# Blockchain Configuration
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_PROJECT_ID
CONTRACT_ADDRESS=0xYOUR_DEPLOYED_CONTRACT_ADDRESS
PRIVATE_KEY=your_ethereum_private_key_without_0x_prefix
RELAY_PORT=3001

# AWS Configuration (for biometric service)
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=your_aws_access_key_id
AWS_SECRET_ACCESS_KEY=your_aws_secret_access_key
S3_BUCKET_NAME=biopay-biometric-images

# API URLs
VITE_API_URL=http://localhost:8080
VITE_BIOMETRIC_API_URL=http://localhost:8001
VITE_BLOCKCHAIN_API_URL=http://localhost:3001

# CORS Settings
CORS_ORIGINS=http://localhost:5173,http://localhost:3000
```

### 2.2 AWS Production Environment Variables

For AWS deployment, you'll create environment variables on the EC2 instance. We'll set this up in **Step 5**.

**Important Files to Add to `.gitignore`:**
```
.env
.env.local
.env.production
biopay-key.pem
secrets/
```

---

## 🚀 Step 3: Deploy AWS Infrastructure (20 minutes)

### 3.1 Automated Deployment (Recommended)

```powershell
# Navigate to AWS folder
cd aws

# Run deployment script
.\deploy-infrastructure.ps1

# Follow the prompts:
# - Environment Name: biopay-production
# - Database Password: [Enter secure password]
# - MongoDB Password: [Enter secure password]
# - EC2 Key Pair: biopay-key
# - Deploy NAT Gateway: no (saves $32/month)
```

The script will:
1. ✅ Create VPC and subnets
2. ✅ Create ECR repositories for Docker images
3. ✅ Deploy RDS PostgreSQL database
4. ✅ Launch EC2 instance with Docker
5. ✅ Set up Application Load Balancer
6. ✅ Configure security groups

**Wait for completion**: ~20-25 minutes ☕

### 3.2 Save Important Outputs

After deployment completes, save these values:

```powershell
# Get EC2 Instance ID
aws cloudformation describe-stacks --stack-name biopay-compute --query 'Stacks[0].Outputs[?OutputKey==`ApplicationServerInstanceId`].OutputValue' --output text

# Get ALB DNS Name
aws cloudformation describe-stacks --stack-name biopay-alb --query 'Stacks[0].Outputs[?OutputKey==`ALBDNSName`].OutputValue' --output text

# Get RDS Endpoint
aws cloudformation describe-stacks --stack-name biopay-databases --query 'Stacks[0].Outputs[?OutputKey==`PostgreSQLEndpoint`].OutputValue' --output text

# Get ECR Repository URIs
aws cloudformation describe-stacks --stack-name biopay-ecr --query 'Stacks[0].Outputs' --output table
```

---

## 📦 Step 4: Build and Push Docker Images (15 minutes)

### 4.1 Login to ECR

```powershell
# Get your AWS account ID
$ACCOUNT_ID = aws sts get-caller-identity --query Account --output text
$REGION = "us-east-1"

# Login to ECR
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"
```

### 4.2 Build and Push All Services

```powershell
# Set ECR prefix
$ECR_PREFIX = "$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/biopay"

# Build Payment Service
cd backend/payment-service
docker build -t $ECR_PREFIX/payment-service:latest .
docker push $ECR_PREFIX/payment-service:latest

# Build Biometric Service
cd ../biometric-service
docker build -t $ECR_PREFIX/biometric-service:latest .
docker push $ECR_PREFIX/biometric-service:latest

# Build Onchain Relay
cd ../../blockchain/onchain-relay
docker build -t $ECR_PREFIX/onchain-relay:latest .
docker push $ECR_PREFIX/onchain-relay:latest

# Build Admin Panel
cd ../../bio_pay_admin
docker build --build-arg VITE_API_URL=http://YOUR_ALB_DNS_HERE -t $ECR_PREFIX/admin-panel:latest .
docker push $ECR_PREFIX/admin-panel:latest

# Build Blockchain Dashboard
cd ../blockchain_dashboard
docker build --build-arg VITE_API_URL=http://YOUR_ALB_DNS_HERE -t $ECR_PREFIX/blockchain-dashboard:latest .
docker push $ECR_PREFIX/blockchain-dashboard:latest
```

**Note**: Replace `YOUR_ALB_DNS_HERE` with the ALB DNS name from Step 3.2

---

## 🖥️ Step 5: Configure EC2 Server (10 minutes)

### 5.1 SSH into EC2 Instance

```powershell
# Get EC2 public IP
$INSTANCE_ID = "i-xxxxxxxxxxxxx"  # From Step 3.2
$EC2_IP = aws ec2 describe-instances --instance-ids $INSTANCE_ID --query 'Reservations[0].Instances[0].PublicIpAddress' --output text

# SSH into server (use Git Bash or WSL)
ssh -i biopay-key.pem ec2-user@$EC2_IP
```

### 5.2 Create Production .env File

On the EC2 server:

```bash
# Navigate to application directory
cd /opt/biopay

# Create .env file
sudo nano .env
```

Paste this content (update with your actual values):

```bash
# Database Configuration
POSTGRES_HOST=YOUR_RDS_ENDPOINT_HERE
POSTGRES_PORT=5432
POSTGRES_DB=biopay
POSTGRES_USER=biopay
POSTGRES_PASSWORD=YOUR_DB_PASSWORD_HERE

MONGODB_HOST=mongodb
MONGODB_PORT=27017
MONGODB_DATABASE=biopay_biometric
MONGODB_USER=biopay
MONGODB_PASSWORD=YOUR_MONGO_PASSWORD_HERE

# Application Secrets
JWT_SECRET=YOUR_JWT_SECRET_32_CHARS_MIN
JWT_EXPIRATION=86400000

# Banking API
BANKING_API_URL=https://your-banking-api.com
BANKING_API_KEY=YOUR_BANKING_API_KEY

# Blockchain Configuration
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_PROJECT_ID
CONTRACT_ADDRESS=0xYOUR_CONTRACT_ADDRESS
PRIVATE_KEY=YOUR_ETHEREUM_PRIVATE_KEY
RELAY_PORT=3001

# AWS Configuration
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=YOUR_AWS_ACCESS_KEY
AWS_SECRET_ACCESS_KEY=YOUR_AWS_SECRET_KEY
S3_BUCKET_NAME=biopay-biometric-images-YOUR_ACCOUNT_ID

# API URLs (use ALB DNS)
VITE_API_URL=http://YOUR_ALB_DNS_HERE
VITE_BIOMETRIC_API_URL=http://YOUR_ALB_DNS_HERE
VITE_BLOCKCHAIN_API_URL=http://YOUR_ALB_DNS_HERE

# CORS Settings
CORS_ORIGINS=http://YOUR_ALB_DNS_HERE
```

**Save**: Press `Ctrl+X`, then `Y`, then `Enter`

### 5.3 Create MongoDB Password File

```bash
# Create secrets directory
sudo mkdir -p /opt/biopay/secrets

# Create MongoDB password file
echo "YOUR_MONGO_PASSWORD_HERE" | sudo tee /opt/biopay/secrets/mongo_password.txt
```

### 5.4 Create docker-compose.yml

```bash
sudo nano /opt/biopay/docker-compose.yml
```

Copy the `docker-compose.yml` from your project root and update image names:

```yaml
services:
  mongodb:
    image: mongo:7.0
    container_name: biopay-mongodb
    restart: always
    ports:
      - "27017:27017"
    environment:
      MONGO_INITDB_ROOT_USERNAME: ${MONGODB_USER}
      MONGO_INITDB_ROOT_PASSWORD_FILE: /run/secrets/mongo_password
      MONGO_INITDB_DATABASE: ${MONGODB_DATABASE}
    secrets:
      - mongo_password
    volumes:
      - mongodb_data:/data/db
    networks:
      - biopay-network

  payment-service:
    image: YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/biopay/payment-service:latest
    container_name: biopay-payment-service
    restart: always
    ports:
      - "8080:8080"
    env_file:
      - .env
    depends_on:
      - mongodb
    networks:
      - biopay-network

  biometric-service:
    image: YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/biopay/biometric-service:latest
    container_name: biopay-biometric-service
    restart: always
    ports:
      - "8001:8001"
    env_file:
      - .env
    depends_on:
      - mongodb
    networks:
      - biopay-network

  onchain-relay:
    image: YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/biopay/onchain-relay:latest
    container_name: biopay-onchain-relay
    restart: always
    ports:
      - "3001:3001"
    env_file:
      - .env
    networks:
      - biopay-network

  admin-panel:
    image: YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/biopay/admin-panel:latest
    container_name: biopay-admin-panel
    restart: always
    ports:
      - "80:80"
    networks:
      - biopay-network

  blockchain-dashboard:
    image: YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/biopay/blockchain-dashboard:latest
    container_name: biopay-blockchain-dashboard
    restart: always
    ports:
      - "81:80"
    networks:
      - biopay-network

secrets:
  mongo_password:
    file: ./secrets/mongo_password.txt

volumes:
  mongodb_data:

networks:
  biopay-network:
    driver: bridge
```

---

## 🎬 Step 6: Start the Services (5 minutes)

### 6.1 Pull Images and Start

```bash
# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com

# Pull all images
docker-compose pull

# Start all services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f
```

### 6.2 Verify Services

```bash
# Check if services are running
curl http://localhost:8080/api/payment/actuator/health
curl http://localhost:8001/health
curl http://localhost:3001/health
```

---

## 🔗 Step 7: Register Services with ALB (5 minutes)

### 7.1 Get Container IP Addresses

On EC2 server:

```bash
# Get payment service IP
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' biopay-payment-service

# Get biometric service IP
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' biopay-biometric-service

# Get onchain relay IP
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' biopay-onchain-relay

# Get admin panel IP
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' biopay-admin-panel

# Get blockchain dashboard IP
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' biopay-blockchain-dashboard
```

### 7.2 Register Targets with ALB

On your local machine:

```powershell
# Get target group ARNs
$PAYMENT_TG = aws elbv2 describe-target-groups --names "biopay-production-payment-tg" --query 'TargetGroups[0].TargetGroupArn' --output text
$BIOMETRIC_TG = aws elbv2 describe-target-groups --names "biopay-production-biometric-tg" --query 'TargetGroups[0].TargetGroupArn' --output text
$BLOCKCHAIN_TG = aws elbv2 describe-target-groups --names "biopay-production-blockchain-tg" --query 'TargetGroups[0].TargetGroupArn' --output text
$ADMIN_TG = aws elbv2 describe-target-groups --names "biopay-production-admin-tg" --query 'TargetGroups[0].TargetGroupArn' --output text
$DASHBOARD_TG = aws elbv2 describe-target-groups --names "biopay-production-dashboard-tg" --query 'TargetGroups[0].TargetGroupArn' --output text

# Register payment service (use IP from Step 7.1)
aws elbv2 register-targets --target-group-arn $PAYMENT_TG --targets Id=172.17.0.X,Port=8080

# Register biometric service
aws elbv2 register-targets --target-group-arn $BIOMETRIC_TG --targets Id=172.17.0.Y,Port=8001

# Register onchain relay
aws elbv2 register-targets --target-group-arn $BLOCKCHAIN_TG --targets Id=172.17.0.Z,Port=3001

# Register admin panel
aws elbv2 register-targets --target-group-arn $ADMIN_TG --targets Id=172.17.0.A,Port=80

# Register blockchain dashboard
aws elbv2 register-targets --target-group-arn $DASHBOARD_TG --targets Id=172.17.0.B,Port=80
```

**Replace** `172.17.0.X`, `172.17.0.Y`, etc. with actual IPs from Step 7.1

### 7.3 Verify Health Checks

```powershell
# Wait 2-3 minutes for health checks, then verify
aws elbv2 describe-target-health --target-group-arn $PAYMENT_TG
aws elbv2 describe-target-health --target-group-arn $BIOMETRIC_TG
aws elbv2 describe-target-health --target-group-arn $BLOCKCHAIN_TG
```

All targets should show `State: healthy`

---

## ✅ Step 8: Test Your Deployment

### 8.1 Test via ALB

```powershell
# Get ALB DNS
$ALB_DNS = aws cloudformation describe-stacks --stack-name biopay-alb --query 'Stacks[0].Outputs[?OutputKey==`ALBDNSName`].OutputValue' --output text

# Test payment service
curl http://$ALB_DNS/api/payment/actuator/health

# Test biometric service
curl http://$ALB_DNS/biometric/health

# Test onchain relay
curl http://$ALB_DNS/health

# Access admin panel
# Open browser: http://$ALB_DNS/admin

# Access blockchain dashboard
# Open browser: http://$ALB_DNS/dashboard
```

### 8.2 Initialize Database

```powershell
# Run database migrations (if needed)
ssh -i biopay-key.pem ec2-user@$EC2_IP
docker-compose exec payment-service bash
# Run your migration commands here
```

---

## 🔄 Step 9: Set Up CI/CD (Optional but Recommended)

### 9.1 Add GitHub Secrets

Go to: `https://github.com/Uni-DevNet/bio_pay_system/settings/secrets/actions`

Add these secrets:
- `AWS_ACCESS_KEY_ID`: Your AWS access key
- `AWS_SECRET_ACCESS_KEY`: Your AWS secret key
- `APP_SERVER_INSTANCE_ID`: EC2 instance ID from Step 3.2
- `VITE_API_URL`: ALB DNS from Step 3.2

### 9.2 Push to Trigger Deployment

```powershell
git add .
git commit -m "Deploy to AWS"
git push origin develop
```

GitHub Actions will automatically:
1. Build Docker images
2. Push to ECR
3. Deploy to EC2
4. Restart services

---

## 📊 Monitoring and Maintenance

### Check Service Status

```bash
# SSH into EC2
ssh -i biopay-key.pem ec2-user@$EC2_IP

# Check running containers
docker-compose ps

# View logs
docker-compose logs -f payment-service
docker-compose logs -f biometric-service
docker-compose logs -f onchain-relay

# Restart a service
docker-compose restart payment-service

# Restart all services
docker-compose restart
```

### Update Services

```bash
# Pull latest images
docker-compose pull

# Recreate containers with new images
docker-compose up -d

# Remove old images
docker image prune -f
```

### Database Backups

```bash
# Backup PostgreSQL (RDS has automatic backups enabled)
# Manual snapshot:
aws rds create-db-snapshot \
  --db-instance-identifier biopay-production-postgres \
  --db-snapshot-identifier biopay-backup-$(date +%Y%m%d)

# Backup MongoDB
docker-compose exec mongodb mongodump --out /data/backup/$(date +%Y%m%d)
```

---

## 🛠️ Troubleshooting

### Service Won't Start

```bash
# Check logs
docker-compose logs service-name

# Check environment variables
docker-compose exec service-name env

# Verify .env file
cat .env
```

### Database Connection Issues

```bash
# Test PostgreSQL connection
docker-compose exec payment-service bash
nc -zv $POSTGRES_HOST 5432

# Test MongoDB connection
docker-compose exec biometric-service bash
nc -zv mongodb 27017
```

### ALB Health Check Failing

```bash
# Check if service is accessible from EC2
curl http://localhost:8080/api/payment/actuator/health

# Check security group rules
aws ec2 describe-security-groups --group-ids sg-xxxxx

# Verify target registration
aws elbv2 describe-target-health --target-group-arn $PAYMENT_TG
```

---

## 📝 Environment Variables Cheat Sheet

### Where Are Environment Variables Stored?

1. **Local Development**: `.env` file in project root
2. **AWS Production**: `/opt/biopay/.env` on EC2 instance
3. **GitHub Secrets**: For CI/CD automation

### How to Update Environment Variables

**Local:**
```powershell
# Edit .env file
notepad .env
# Restart services
docker-compose restart
```

**AWS Production:**
```bash
# SSH into EC2
ssh -i biopay-key.pem ec2-user@$EC2_IP

# Edit .env file
sudo nano /opt/biopay/.env

# Restart services
cd /opt/biopay
docker-compose restart
```

**GitHub Secrets:**
- Go to repository → Settings → Secrets and variables → Actions
- Click "New repository secret"
- Add/Update secret

### Critical Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `POSTGRES_HOST` | RDS endpoint | `biopay-prod.xxxxx.rds.amazonaws.com` |
| `POSTGRES_PASSWORD` | Database password | `SecurePassword123!` |
| `JWT_SECRET` | JWT signing key (min 32 chars) | `your-very-secure-jwt-secret-key-here` |
| `SEPOLIA_RPC_URL` | Ethereum RPC URL | `https://sepolia.infura.io/v3/PROJECT_ID` |
| `CONTRACT_ADDRESS` | Smart contract address | `0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb` |
| `PRIVATE_KEY` | Ethereum private key | `abc123...` (without 0x prefix) |
| `BANKING_API_KEY` | Banking service API key | `bank-api-key-here` |

---

## 🎉 You're Done!

Your BioPay system is now live on AWS! 

**Access your services:**
- Payment API: `http://YOUR_ALB_DNS/api/payment/`
- Biometric API: `http://YOUR_ALB_DNS/biometric/`
- Blockchain API: `http://YOUR_ALB_DNS/`
- Admin Panel: `http://YOUR_ALB_DNS/admin`
- Blockchain Dashboard: `http://YOUR_ALB_DNS/dashboard`

**Next Steps:**
1. Set up a custom domain (optional)
2. Enable HTTPS with SSL certificate (recommended for production)
3. Configure auto-scaling (if needed)
4. Set up CloudWatch alarms for monitoring

**Need Help?**
- Check logs: `docker-compose logs -f`
- Review AWS CloudFormation events in AWS Console
- Check security group rules if services can't connect
