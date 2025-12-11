# AWS Deployment Guide - BioPay System

## 🚀 Quick Deployment Steps

### Prerequisites Checklist

- [ ] AWS Account created and configured
- [ ] AWS CLI installed and configured (`aws configure`)
- [ ] SSH key pair created (or will create during deployment)
- [ ] Docker images tested locally
- [ ] All environment variables prepared

---

## Step 1: Create SSH Key Pair (2 minutes)

```powershell
# Create EC2 key pair
aws ec2 create-key-pair --key-name biopay-key --query 'KeyMaterial' --output text | Out-File -FilePath biopay-key.pem -Encoding ASCII

# Save this file securely - you'll need it to SSH into EC2
```

---

## Step 2: Deploy Infrastructure (20 minutes)

### 2.1 Deploy VPC and Network

```powershell
cd aws/cloudformation

aws cloudformation create-stack `
  --stack-name biopay-network `
  --template-body file://01-vpc-network.yml `
  --parameters ParameterKey=EnvironmentName,ParameterValue=biopay-production

# Wait for completion (5-7 minutes)
aws cloudformation wait stack-create-complete --stack-name biopay-network

# Verify
aws cloudformation describe-stacks --stack-name biopay-network --query 'Stacks[0].StackStatus'
```

### 2.2 Deploy ECR Repositories

```powershell
aws cloudformation create-stack `
  --stack-name biopay-ecr `
  --template-body file://05-ecr.yml `
  --parameters ParameterKey=EnvironmentName,ParameterValue=biopay-production

# Wait for completion (2-3 minutes)
aws cloudformation wait stack-create-complete --stack-name biopay-ecr

# Get repository URIs
aws cloudformation describe-stacks --stack-name biopay-ecr --query 'Stacks[0].Outputs'
```

### 2.3 Deploy RDS PostgreSQL

```powershell
aws cloudformation create-stack `
  --stack-name biopay-databases `
  --template-body file://02-databases.yml `
  --parameters `
    ParameterKey=EnvironmentName,ParameterValue=biopay-production `
    ParameterKey=DBMasterUsername,ParameterValue=biopay `
    ParameterKey=DBMasterPassword,ParameterValue=YOUR_SECURE_DB_PASSWORD `
    ParameterKey=MongoMasterUsername,ParameterValue=biopay `
    ParameterKey=MongoMasterPassword,ParameterValue=YOUR_SECURE_MONGO_PASSWORD

# Wait for completion (10-15 minutes)
aws cloudformation wait stack-create-complete --stack-name biopay-databases

# Get RDS endpoint
aws cloudformation describe-stacks --stack-name biopay-databases --query 'Stacks[0].Outputs[?OutputKey==`PostgreSQLEndpoint`].OutputValue' --output text
```

### 2.4 Deploy EC2 Instance

```powershell
aws cloudformation create-stack `
  --stack-name biopay-compute `
  --template-body file://03-ec2-compute.yml `
  --parameters `
    ParameterKey=EnvironmentName,ParameterValue=biopay-production `
    ParameterKey=KeyPairName,ParameterValue=biopay-key `
  --capabilities CAPABILITY_NAMED_IAM

# Wait for completion (10-12 minutes)
aws cloudformation wait stack-create-complete --stack-name biopay-compute

# Get instance details
$INSTANCE_ID = aws cloudformation describe-stacks --stack-name biopay-compute --query 'Stacks[0].Outputs[?OutputKey==`ApplicationServerInstanceId`].OutputValue' --output text
echo "Instance ID: $INSTANCE_ID"

# Get instance public IP
$EC2_IP = aws ec2 describe-instances --instance-ids $INSTANCE_ID --query 'Reservations[0].Instances[0].PublicIpAddress' --output text
echo "EC2 Public IP: $EC2_IP"
```

---

## Step 3: Build and Push Docker Images (15 minutes)

### 3.1 Login to ECR

```powershell
$ACCOUNT_ID = aws sts get-caller-identity --query Account --output text
$REGION = "ap-southeast-1"

aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"
```

### 3.2 Build and Push All Services

```powershell
$ECR_PREFIX = "$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/biopay"

# Payment Service
cd ../../backend/payment-service
docker build -t $ECR_PREFIX/payment-service:latest .
docker push $ECR_PREFIX/payment-service:latest

# Biometric Service
cd ../biometric-service
docker build -t $ECR_PREFIX/biometric-service:latest .
docker push $ECR_PREFIX/biometric-service:latest

# Onchain Relay
cd ../../blockchain/onchain-relay
docker build -t $ECR_PREFIX/onchain-relay:latest .
docker push $ECR_PREFIX/onchain-relay:latest

# Admin Panel
cd ../../bio_pay_admin
docker build -t $ECR_PREFIX/admin-panel:latest .
docker push $ECR_PREFIX/admin-panel:latest

# Blockchain Dashboard
cd ../blockchain_dashboard
docker build -t $ECR_PREFIX/blockchain-dashboard:latest .
docker push $ECR_PREFIX/blockchain-dashboard:latest

cd ..
```

---

## Step 4: Configure EC2 Instance (10 minutes)

### 4.1 SSH into EC2

```powershell
ssh -i biopay-key.pem ec2-user@$EC2_IP
```

### 4.2 Create .env File

On EC2 instance:

```bash
cd /opt/biopay
sudo nano .env
```

Paste this (update with your actual values):

```bash
# Database Configuration
POSTGRES_HOST=YOUR_RDS_ENDPOINT_HERE
POSTGRES_PORT=5432
POSTGRES_DB=biopay
POSTGRES_USER=biopay
POSTGRES_PASSWORD=YOUR_DB_PASSWORD

MONGODB_HOST=mongodb
MONGODB_PORT=27017
MONGODB_DATABASE=biopay_biometric
MONGODB_USER=biopay
MONGODB_PASSWORD=YOUR_MONGO_PASSWORD

# JWT
JWT_SECRET=YOUR_JWT_SECRET_32_CHARS_MIN
JWT_EXPIRATION=86400000
JWT_REFRESH_EXPIRATION=604800000

# Banking Service
BANKING_SERVICE_URL=https://your-banking-api.com
BIOPAY_PLATFORM_TOKEN=YOUR_PLATFORM_TOKEN

# Blockchain
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_PROJECT_ID
CONTRACT_ADDRESS=0xYOUR_CONTRACT_ADDRESS
PRIVATE_KEY=YOUR_ETHEREUM_PRIVATE_KEY
BLOCKCHAIN_ENABLED=true

# Email (Optional)
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=your-email@gmail.com
MAIL_PASSWORD=your-app-password
EMAIL_FROM=noreply@biopay.com
EMAIL_FROM_NAME=BioPay
SUPPORT_EMAIL=support@biopay.com

# CORS
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173

# Frontend
VITE_API_BASE=http://$EC2_IP:8080
VITE_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_PROJECT_ID
VITE_CONTRACT_ADDRESS=0xYOUR_CONTRACT_ADDRESS
```

Save: `Ctrl+X`, `Y`, `Enter`

### 4.3 Create MongoDB Password File

```bash
sudo mkdir -p /opt/biopay/secrets
echo "YOUR_MONGO_PASSWORD" | sudo tee /opt/biopay/secrets/mongo_password.txt
```

### 4.4 Update docker-compose.yml with ECR Images

```bash
sudo nano /opt/biopay/docker-compose.yml
```

Replace image names with your ECR repository URIs (from Step 2.2):

```yaml
version: '3.8'

services:
  mongodb:
    image: mongo:7.0
    container_name: biopay-mongodb
    restart: always
    environment:
      MONGO_INITDB_ROOT_USERNAME: ${MONGODB_USER}
      MONGO_INITDB_ROOT_PASSWORD: ${MONGODB_PASSWORD}
      MONGO_INITDB_DATABASE: ${MONGODB_DATABASE}
    volumes:
      - mongodb_data:/data/db
    ports:
      - "27017:27017"
    networks:
      - biopay-network

  payment-service:
    image: YOUR_ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/payment-service:latest
    container_name: biopay-payment-service
    restart: always
    env_file:
      - .env
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://${POSTGRES_HOST}:5432/${POSTGRES_DB}
      SPRING_DATASOURCE_USERNAME: ${POSTGRES_USER}
      SPRING_DATASOURCE_PASSWORD: ${POSTGRES_PASSWORD}
      BIOMETRIC_SERVICE_URL: http://biometric-service:8001
      BLOCKCHAIN_SERVICE_URL: http://onchain-relay:3001
    ports:
      - "8080:8080"
    depends_on:
      - mongodb
    networks:
      - biopay-network

  biometric-service:
    image: YOUR_ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/biometric-service:latest
    container_name: biopay-biometric-service
    restart: always
    env_file:
      - .env
    environment:
      MONGODB_URL: mongodb://${MONGODB_USER}:${MONGODB_PASSWORD}@mongodb:27017/${MONGODB_DATABASE}?authSource=admin
    ports:
      - "8001:8001"
    depends_on:
      - mongodb
    networks:
      - biopay-network

  onchain-relay:
    image: YOUR_ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/onchain-relay:latest
    container_name: biopay-onchain-relay
    restart: always
    env_file:
      - .env
    ports:
      - "3001:3001"
    networks:
      - biopay-network

  admin-panel:
    image: YOUR_ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/admin-panel:latest
    container_name: biopay-admin-panel
    restart: always
    ports:
      - "3000:80"
    networks:
      - biopay-network

  blockchain-dashboard:
    image: YOUR_ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/blockchain-dashboard:latest
    container_name: biopay-blockchain-dashboard
    restart: always
    ports:
      - "3002:80"
    networks:
      - biopay-network

networks:
  biopay-network:
    driver: bridge

volumes:
  mongodb_data:
```

---

## Step 5: Start Services (5 minutes)

Still on EC2:

```bash
# Login to ECR
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin YOUR_ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com

# Pull all images
cd /opt/biopay
docker-compose pull

# Start all services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f
```

---

## Step 6: Verify Deployment (5 minutes)

### 6.1 Check Service Health

From your local machine:

```powershell
# Payment Service
curl http://$EC2_IP:8080/api/v1/actuator/health

# Biometric Service
curl http://$EC2_IP:8001/health

# Onchain Relay
curl http://$EC2_IP:3001/health

# Admin Panel
# Open browser: http://$EC2_IP:3000

# Blockchain Dashboard
# Open browser: http://$EC2_IP:3002
```

### 6.2 Check Logs on EC2

```bash
# View all logs
docker-compose logs --tail=100

# Check specific service
docker-compose logs -f payment-service
docker-compose logs -f biometric-service
docker-compose logs -f onchain-relay
```

---

## Step 7: Configure GitHub Actions CI/CD (Optional)

### 7.1 Add GitHub Secrets

Go to: `https://github.com/Uni-DevNet/bio_pay_system/settings/secrets/actions`

Add these secrets:

- `AWS_ACCESS_KEY_ID` - Your AWS access key
- `AWS_SECRET_ACCESS_KEY` - Your AWS secret key
- `APP_SERVER_INSTANCE_ID` - EC2 instance ID from Step 2.4
- `VITE_API_URL` - `http://YOUR_EC2_IP:8080/api/v1`
- `ETHEREUM_RPC_URL` - Your Infura URL
- `CONTRACT_ADDRESS` - Your deployed contract address

### 7.2 Test CI/CD

```powershell
git add .
git commit -m "Deploy to AWS"
git push origin develop
```

GitHub Actions will automatically build and deploy on push!

---

## 📊 Access Your Services

After successful deployment:

- **Payment API**: http://YOUR_EC2_IP:8080/api/v1/swagger-ui.html
- **Biometric API**: http://YOUR_EC2_IP:8001/docs
- **Blockchain API**: http://YOUR_EC2_IP:3001/health
- **Admin Panel**: http://YOUR_EC2_IP:3000
- **Blockchain Dashboard**: http://YOUR_EC2_IP:3002
- **RDS PostgreSQL**: `YOUR_RDS_ENDPOINT:5432`

---

## 🛠️ Troubleshooting

### Container Won't Start

```bash
docker-compose logs service-name
docker-compose restart service-name
```

### Database Connection Failed

```bash
# Test PostgreSQL connection
nc -zv YOUR_RDS_ENDPOINT 5432

# Check .env file
cat .env
```

### Can't Access Services

```bash
# Check security group rules
aws ec2 describe-security-groups --group-ids sg-xxxxx

# Verify ports are open in AWS Console:
# EC2 → Security Groups → biopay-production-App-SG
# Add inbound rules for ports: 8080, 8001, 3001, 3000, 3002
```

### Need to Update Services

```bash
# Pull latest images
docker-compose pull

# Recreate containers
docker-compose up -d

# Or rebuild specific service
docker-compose up -d --build payment-service
```

---

## 💰 Cost Estimate

**Year 1 (Free Tier)**: $0/month

**After Free Tier**:
- EC2 t2.micro: ~$8/month
- RDS db.t3.micro: ~$15/month
- Data Transfer: ~$10/month
- **Total**: ~$33/month

---

## ✅ Deployment Checklist

- [ ] VPC and Network created
- [ ] ECR repositories created
- [ ] RDS PostgreSQL deployed
- [ ] EC2 instance running
- [ ] Docker images pushed to ECR
- [ ] .env file configured on EC2
- [ ] All services running
- [ ] Health checks passing
- [ ] GitHub Secrets configured
- [ ] CI/CD pipeline working

---

## 🎉 You're Live!

Your BioPay system is now running on AWS! 

**Next Steps**:
1. Set up a custom domain (optional)
2. Enable HTTPS with SSL certificate
3. Configure CloudWatch alarms
4. Set up automated backups
5. Enable auto-scaling (if needed)
