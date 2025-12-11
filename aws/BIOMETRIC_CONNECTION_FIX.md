# Biometric Service Connection Fix

## Problem
The payment service cannot connect to the biometric service because it's trying to connect to `localhost:8001` instead of using the Docker network service name `biometric-service:8001`.

**Error:**
```
Connection refused: localhost/127.0.0.1:8001
```

## Root Cause
The `BIOMETRIC_SERVICE_URL` environment variable is not set in the `/opt/biopay/.env` file, so the payment service defaults to `localhost:8001`.

---

## Quick Fix (Automated)

1. **Upload the fix script to EC2:**
   ```bash
   scp -i your-key.pem aws/fix-biometric-connection.sh ec2-user@your-ec2-ip:/tmp/
   ```

2. **SSH into EC2 and run the script:**
   ```bash
   ssh -i your-key.pem ec2-user@your-ec2-ip
   sudo bash /tmp/fix-biometric-connection.sh
   ```

---

## Manual Fix

### Step 1: SSH into your EC2 instance
```bash
ssh -i your-key.pem ec2-user@your-ec2-ip
```

### Step 2: Edit the docker-compose.yml file
```bash
sudo nano /opt/biopay/docker-compose.yml
```

### Step 3: Find the payment-service section and add environment variables

Look for the `payment-service` section and update the `environment:` section to include:

```yaml
  payment-service:
    image: 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/payment-service:latest
    container_name: payment-service
    restart: always
    ports:
      - "8080:8080"
    environment:
      SPRING_PROFILES_ACTIVE: production
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/biopay
      SPRING_DATASOURCE_USERNAME: biopay
      SPRING_DATASOURCE_PASSWORD: ${DB_PASSWORD:-BioPay@Production!2024}
      BIOMETRIC_SERVICE_URL: http://biometric-service:8001  # <- ADD THIS
      BLOCKCHAIN_SERVICE_URL: http://onchain-relay:3001      # <- ADD THIS
    env_file:
      - /opt/biopay/.env
```

**Important:** The `BIOMETRIC_SERVICE_URL` must be in the `environment:` section, not just in the `.env` file!

### Step 4: Save the file
- Press `Ctrl + O` to save
- Press `Enter` to confirm
- Press `Ctrl + X` to exit

### Step 5: Recreate the payment service container
```bash
cd /opt/biopay
sudo docker-compose stop payment-service
sudo docker-compose rm -f payment-service
sudo docker-compose up -d payment-service
```

**Why recreate instead of restart?** Because environment variables are set when the container is created, not when it starts.

### Step 6: Verify the fix
```bash
# Check if payment service is running
docker ps | grep payment-service

# Check the environment variables inside the container
docker exec payment-service env | grep BIOMETRIC

# Check the logs
docker logs -f payment-service
```

You should see:
```
BIOMETRIC_SERVICE_URL=http://biometric-service:8001
```

### Step 7: Test the connection
```bash
# Test connectivity from payment-service to biometric-service
docker exec payment-service curl -f http://biometric-service:8001/health
```

Expected output:
```json
{"status":"healthy","service":"biometric-service",...}
```

Now try linking a face again from your mobile app.

---

## Verification Commands

### Check environment variables in the container:
```bash
docker exec payment-service env | grep BIOMETRIC
```

Expected output:
```
BIOMETRIC_SERVICE_URL=http://biometric-service:8001
BIOMETRIC_SERVICE_TIMEOUT=30000
```

### Test connectivity between containers:
```bash
# From payment-service to biometric-service
docker exec payment-service curl -f http://biometric-service:8001/health
```

Expected: HTTP 200 OK response

### Check both services are on the same network:
```bash
docker network inspect biopay_biopay-network
```

You should see both `payment-service` and `biometric-service` in the containers list.

---

## Additional Troubleshooting

### If biometric service is not responding:
```bash
# Check biometric service logs
docker logs biometric-service

# Restart biometric service
docker-compose restart biometric-service
```

### If still not working:
```bash
# Restart all services
docker-compose restart

# Or full restart
docker-compose down
docker-compose up -d
```

### Check Docker network:
```bash
# List all networks
docker network ls

# Inspect biopay network
docker network inspect biopay_biopay-network
```

---

## Prevention

To avoid this issue in future deployments, ensure your `.env` file on EC2 always includes:

```bash
# Service URLs (use Docker service names)
BIOMETRIC_SERVICE_URL=http://biometric-service:8001
BLOCKCHAIN_SERVICE_URL=http://onchain-relay:3001

# Service Timeouts
BIOMETRIC_SERVICE_TIMEOUT=30000
BLOCKCHAIN_RELAY_TIMEOUT=30000
```

---

## Why This Works

In Docker Compose, services communicate using their service names as hostnames. Docker's internal DNS resolves `biometric-service` to the actual container IP within the `biopay-network`.

- ❌ `localhost:8001` - Points to the payment-service container itself
- ✅ `biometric-service:8001` - Points to the biometric-service container via Docker network

---

## Related Files
- `/opt/biopay/.env` - Environment variables
- `/opt/biopay/docker-compose.yml` - Docker Compose configuration
- `backend/payment-service/src/main/resources/application.yml` - Spring Boot configuration
