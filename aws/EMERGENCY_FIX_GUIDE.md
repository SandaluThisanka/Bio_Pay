# Emergency Fix Guide - BioPay EC2 Deployment

## Issues Identified
1. **Biometric Service Crashing**: `CORS_ORIGINS` configuration error (JSON parsing failure)
2. **PostgreSQL Missing**: Payment service needs PostgreSQL database to run
3. **Old Image**: Biometric service using 10-hour-old image with unfixed code

## Code Changes Applied ✅
- Fixed `backend/biometric-service/app/config.py` - Changed CORS_ORIGINS to string type
- Fixed `backend/biometric-service/app/main.py` - Updated CORS middleware parsing
- Committed and pushed to `develop` branch

---

## Quick Fix on EC2 (Recommended - 5 minutes)

### Option 1: Run the Quick Fix Script

**On your local machine:**
```bash
# Copy the fix script to EC2
scp -i ~/.ssh/biopay-key.pem aws/ec2-quick-fix.sh ec2-user@<EC2-IP>:/tmp/

# SSH to EC2
ssh -i ~/.ssh/biopay-key.pem ec2-user@<EC2-IP>

# On EC2 instance:
chmod +x /tmp/ec2-quick-fix.sh
sudo bash /tmp/ec2-quick-fix.sh
```

This script will:
- Stop all services
- Create new docker-compose.yml with PostgreSQL
- Pull latest images (including the fixed biometric service)
- Start all services including PostgreSQL

**Then rebuild and push the fixed biometric image** (see Option 2 below).

---

### Option 2: Manual Step-by-Step Fix

**Step 1: SSH to EC2**
```bash
ssh -i ~/.ssh/biopay-key.pem ec2-user@<EC2-IP>
```

**Step 2: Stop all services**
```bash
cd /opt/biopay
docker-compose down
```

**Step 3: Update docker-compose.yml**
```bash
# Backup existing file
cp docker-compose.yml docker-compose.yml.backup

# Edit the file
nano docker-compose.yml
```

Add PostgreSQL service at the top (after `services:`):
```yaml
  postgres:
    image: postgres:16-alpine
    container_name: biopay-postgres
    restart: always
    environment:
      POSTGRES_DB: biopay
      POSTGRES_USER: biopay
      POSTGRES_PASSWORD: ${DB_PASSWORD:-BioPay@Production!2024}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"
    networks:
      - biopay-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U biopay"]
      interval: 10s
      timeout: 5s
      retries: 5
```

Update payment-service to add database connection:
```yaml
  payment-service:
    # ... existing config ...
    environment:
      SPRING_PROFILES_ACTIVE: production
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/biopay
      SPRING_DATASOURCE_USERNAME: biopay
      SPRING_DATASOURCE_PASSWORD: ${DB_PASSWORD:-BioPay@Production!2024}
    depends_on:
      postgres:
        condition: service_healthy
```

Add to biometric-service:
```yaml
  biometric-service:
    # ... existing config ...
    environment:
      CORS_ORIGINS: "*"
```

Add volumes section at the bottom:
```yaml
volumes:
  postgres_data:
```

Save and exit (Ctrl+X, Y, Enter in nano)

**Step 4: Start services**
```bash
docker-compose up -d
```

**Step 5: Verify services**
```bash
docker ps
docker logs biopay-postgres
docker logs payment-service
docker logs biometric-service
```

---

## Rebuild & Deploy Fixed Biometric Service

**Important**: The biometric service on EC2 is using an old image from 10 hours ago. You need to rebuild and push the fixed version.

### On Your Local Machine (Windows):

```powershell
cd D:\NIBM\2nd Year\Final Project\bio_pay_system\backend\biometric-service

# Build the image
docker build -t biopay/biometric-service:latest .

# Tag for ECR
docker tag biopay/biometric-service:latest 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/biometric-service:latest

# Login to ECR
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com

# Push to ECR
docker push 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/biometric-service:latest
```

### Then on EC2:

```bash
cd /opt/biopay

# Login to ECR
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com

# Pull latest image
docker pull 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/biometric-service:latest

# Restart biometric service
docker-compose stop biometric-service
docker-compose rm -f biometric-service
docker-compose up -d biometric-service

# Check logs
docker logs -f biometric-service
```

---

## Verification Commands

After deployment, verify everything is working:

```bash
# Check all containers are running
docker ps

# Expected output should show:
# - biopay-postgres (healthy)
# - payment-service (Up)
# - biometric-service (Up)
# - onchain-relay (healthy)
# - admin-panel (healthy)
# - blockchain-dashboard (healthy)

# Check individual service logs
docker logs biometric-service --tail 50
docker logs payment-service --tail 50
docker logs biopay-postgres --tail 20

# Test endpoints
curl http://localhost:8001/health  # Biometric service
curl http://localhost:8080/actuator/health  # Payment service
curl http://localhost:3001/health  # Onchain relay

# Check database
docker exec -it biopay-postgres psql -U biopay -d biopay -c "\dt"
```

---

## Environment Variables

Ensure `/opt/biopay/.env` contains:

```env
# Database
DB_PASSWORD=BioPay@Production!2024

# MongoDB (Atlas)
MONGODB_URL=mongodb+srv://your-connection-string
MONGODB_DATABASE=biopay_biometric

# JWT
JWT_SECRET=your-jwt-secret-key

# Blockchain
SEPOLIA_RPC_URL=your-rpc-url
CONTRACT_ADDRESS=your-contract-address
PRIVATE_KEY=your-private-key

# Other required variables...
```

---

## Troubleshooting

### If biometric service still crashes:
```bash
# Check exact error
docker logs biometric-service

# Check if CORS_ORIGINS is set
docker exec biometric-service env | grep CORS

# Manually set it and restart
docker-compose down biometric-service
# Add to docker-compose.yml: CORS_ORIGINS: "*"
docker-compose up -d biometric-service
```

### If payment service can't connect to database:
```bash
# Verify PostgreSQL is running
docker ps | grep postgres

# Check PostgreSQL logs
docker logs biopay-postgres

# Test database connection
docker exec -it biopay-postgres psql -U biopay -d biopay -c "SELECT 1"

# Check payment service environment
docker exec payment-service env | grep DATASOURCE
```

### If PostgreSQL fails to start:
```bash
# Check for port conflicts
sudo netstat -tlnp | grep 5432

# Check volumes
docker volume ls | grep postgres

# Remove and recreate if needed
docker volume rm biopay_postgres_data
docker-compose up -d postgres
```

---

## Summary

✅ **Code Fixed**: CORS_ORIGINS parsing issue resolved
✅ **PostgreSQL Added**: Database now included in docker-compose
✅ **Scripts Created**: Quick fix script and rebuild script available

**Next Steps:**
1. Run the quick fix script on EC2 OR follow manual steps
2. Rebuild and push the fixed biometric service image
3. Pull and restart on EC2
4. Verify all services are running correctly
