# BioPay System - Local Testing Guide

## 🚀 Quick Start (5 Minutes)

### Prerequisites
- ✅ Docker Desktop installed and running
- ✅ Git installed
- ✅ 8GB+ RAM available
- ✅ Ports available: 80, 3000, 3001, 3002, 5432, 8001, 8080, 27017

---

## 📝 Step 1: Environment Setup (2 minutes)

### Create `.env` File

Create a `.env` file in the project root:

```bash
# Copy the example file
cp .env.example .env
```

Or manually create `.env` with these **minimum required** variables:

```bash
# Database
DB_USER=biopay
DB_PASSWORD=biopay123
MONGO_USER=biopay
MONGO_PASSWORD=biopay123

# JWT
JWT_SECRET=biopay-local-development-secret-key-minimum-32-characters

# Banking Service (Mock for local testing)
BANKING_SERVICE_URL=http://localhost:5000
BIOPAY_PLATFORM_TOKEN=7d2f44f9-21fb-47c5-8b73-228556f8bfb7

# Blockchain (Use public testnet)
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_PROJECT_ID
CONTRACT_ADDRESS=0x_your_contract_address
PRIVATE_KEY=your_private_key_without_0x
BLOCKCHAIN_ENABLED=true

# Email (Optional - use Mailtrap for testing)
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=your_mailtrap_username
MAIL_PASSWORD=your_mailtrap_password
EMAIL_FROM=noreply@biopay.local
EMAIL_FROM_NAME=BioPay Local
SUPPORT_EMAIL=support@biopay.local

# Frontend URLs
VITE_API_BASE=http://localhost:8080
VITE_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_PROJECT_ID
VITE_CONTRACT_ADDRESS=0x_your_contract_address

# CORS
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173,http://localhost:8080
```

### Get Blockchain Credentials (If you don't have them)

1. **Infura Project ID**:
   - Go to https://infura.io/
   - Sign up and create a new project
   - Copy the Project ID from Sepolia endpoint

2. **Deploy Contract** (if not deployed yet):
   ```bash
   cd blockchain
   npm install
   npx hardhat run scripts/deploy.js --network sepolia
   # Copy the contract address from output
   ```

3. **Private Key**:
   - Use MetaMask or create a new wallet
   - Export private key (without 0x prefix)
   - ⚠️ **Use testnet wallet only - never use real funds!**

---

## 🐳 Step 2: Start All Services (1 minute)

### Option A: Start Everything

```bash
# Build and start all services
docker-compose up --build

# Or run in background
docker-compose up -d --build
```

### Option B: Start Specific Services

```bash
# Just databases
docker-compose up postgres mongodb

# Backend services only
docker-compose up postgres mongodb payment-service biometric-service onchain-relay

# Full stack
docker-compose up --build
```

---

## ✅ Step 3: Verify Services (1 minute)

### Check Running Containers

```powershell
# List all running containers
docker-compose ps

# Should show:
# - postgres (port 5432)
# - mongodb (port 27017)
# - payment-service (port 8080)
# - biometric-service (port 8001)
# - onchain-relay (port 3001)
# - api-gateway (port 80)
# - admin-panel (port 3000)
# - blockchain-dashboard (port 3002)
```

### Health Checks

Open your browser and check:

1. **Payment Service**: http://localhost:8080/api/v1/actuator/health
   ```json
   {"status":"UP"}
   ```

2. **Biometric Service**: http://localhost:8001/health
   ```json
   {"status":"healthy","service":"biometric-service"}
   ```

3. **Onchain Relay**: http://localhost:3001/health
   ```json
   {"status":"ok","blockchain":{"connected":true}}
   ```

4. **Admin Panel**: http://localhost:3000

5. **Blockchain Dashboard**: http://localhost:3002

6. **API Gateway**: http://localhost/api/payment/actuator/health

---

## 🧪 Step 4: Test the APIs

### Using Swagger UI

1. **Payment Service API Docs**: http://localhost:8080/swagger-ui.html
2. **Biometric Service API Docs**: http://localhost:8001/docs

### Using curl

#### 1. Register a User

```bash
curl -X POST http://localhost:8080/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "Test123!",
    "fullName": "Test User",
    "phoneNumber": "+1234567890"
  }'
```

#### 2. Login

```bash
curl -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "Test123!"
  }'
```

Save the JWT token from response.

#### 3. Test Biometric Enrollment

```bash
# First, capture a face image and convert to base64
# Or use a test image
curl -X POST http://localhost:8001/biometric/enroll \
  -H "Content-Type: application/json" \
  -d '{
    "merchant_id": 1,
    "image_base64": "YOUR_BASE64_IMAGE_HERE"
  }'
```

#### 4. Test Blockchain Recording

```bash
curl -X POST http://localhost:3001/record-transaction \
  -H "Content-Type: application/json" \
  -d '{
    "txIdOffchain": "test-tx-001",
    "amount": "1000",
    "timestamp": "1700000000",
    "fromId": "user1",
    "toId": "merchant1"
  }'
```

---

## 📊 Step 5: View Logs

```bash
# View all logs
docker-compose logs -f

# View specific service logs
docker-compose logs -f payment-service
docker-compose logs -f biometric-service
docker-compose logs -f onchain-relay

# View last 100 lines
docker-compose logs --tail=100 payment-service
```

---

## 🗄️ Step 6: Access Databases (Optional)

### PostgreSQL

```bash
# Connect to PostgreSQL
docker exec -it biopay-postgres psql -U biopay -d biopay

# List tables
\dt

# Query users
SELECT * FROM users;

# Exit
\q
```

### MongoDB

```bash
# Connect to MongoDB
docker exec -it biopay-mongodb mongosh -u biopay -p biopay123

# Switch to database
use biopay_biometric

# List collections
show collections

# Query faces
db.faces.find().pretty()

# Exit
exit
```

---

## 🧹 Troubleshooting

### Port Already in Use

```bash
# Find process using port
netstat -ano | findstr :8080

# Kill the process (PowerShell as Admin)
Stop-Process -Id PID_NUMBER -Force

# Or change port in docker-compose.yml
# Change "8080:8080" to "8081:8080"
```

### Container Won't Start

```bash
# Check logs
docker-compose logs service-name

# Rebuild without cache
docker-compose build --no-cache service-name
docker-compose up service-name

# Remove and recreate
docker-compose down
docker-compose up --build
```

### Database Connection Failed

```bash
# Make sure databases are healthy
docker-compose ps

# Restart databases
docker-compose restart postgres mongodb

# Check database logs
docker-compose logs postgres
docker-compose logs mongodb
```

### Out of Memory

```bash
# Stop unnecessary services
docker-compose stop admin-panel blockchain-dashboard

# Or increase Docker memory limit
# Docker Desktop → Settings → Resources → Memory (set to 4GB+)
```

### Build Failed

```bash
# Clean everything
docker-compose down -v
docker system prune -a

# Rebuild
docker-compose up --build
```

---

## 🔄 Common Commands

### Stop Services

```bash
# Stop all services
docker-compose down

# Stop and remove volumes (deletes data)
docker-compose down -v

# Stop specific service
docker-compose stop payment-service
```

### Restart Services

```bash
# Restart all
docker-compose restart

# Restart specific service
docker-compose restart payment-service
```

### Update After Code Changes

```bash
# Rebuild and restart specific service
docker-compose up -d --build payment-service

# Rebuild all
docker-compose up -d --build
```

### Clean Up

```bash
# Remove stopped containers
docker-compose down

# Remove volumes (deletes database data)
docker-compose down -v

# Remove all unused Docker resources
docker system prune -a
```

---

## 🎯 Testing Workflow Example

### Complete Payment Flow Test

1. **Register User**
   ```bash
   curl -X POST http://localhost:8080/api/v1/auth/register \
     -H "Content-Type: application/json" \
     -d '{"username":"buyer1","email":"buyer@test.com","password":"Test123!","fullName":"Buyer One"}'
   ```

2. **Register Merchant**
   ```bash
   curl -X POST http://localhost:8080/api/v1/merchants/register \
     -H "Content-Type: application/json" \
     -d '{"businessName":"Test Shop","ownerName":"Owner","email":"shop@test.com","phoneNumber":"+1234567890"}'
   ```

3. **Login as User**
   ```bash
   curl -X POST http://localhost:8080/api/v1/auth/login \
     -H "Content-Type: application/json" \
     -d '{"username":"buyer1","password":"Test123!"}'
   ```
   Save the token.

4. **Enroll Face**
   - Use the merchant app or curl to enroll face
   - Get face_id from response

5. **Link Face to User**
   ```bash
   curl -X POST http://localhost:8080/api/v1/users/link-face \
     -H "Authorization: Bearer YOUR_TOKEN" \
     -H "Content-Type: application/json" \
     -d '{"faceId":"FACE_ID_FROM_ENROLLMENT"}'
   ```

6. **Create Payment**
   ```bash
   curl -X POST http://localhost:8080/api/v1/payments/create \
     -H "Authorization: Bearer YOUR_TOKEN" \
     -H "Content-Type: application/json" \
     -d '{"merchantId":1,"amount":100.00,"description":"Test purchase"}'
   ```

7. **Verify Face & Process Payment**
   - Use biometric verification
   - Payment will be recorded on blockchain automatically

---

## 📱 Testing Frontend Apps

### Admin Panel (http://localhost:3000)

1. **Login** with merchant credentials
2. **View dashboard** - transactions, analytics
3. **Manage merchants** - approve/reject
4. **View payments** - pending, completed

### Blockchain Dashboard (http://localhost:3002)

1. **View transactions** recorded on blockchain
2. **Check contract stats** - total transactions
3. **View blockchain status** - network, block number
4. **Search transactions** by ID

---

## 🔐 Test Credentials

### Default Admin
- Username: `admin`
- Password: `admin123` (configure in application)

### Test Users (Create via API)
- Username: `testuser`
- Password: `Test123!`

### Database Access
- PostgreSQL: `biopay` / `biopay123`
- MongoDB: `biopay` / `biopay123`

---

## 📈 Performance Tips

1. **Use build cache**:
   ```bash
   # Only rebuild changed services
   docker-compose up -d --build payment-service
   ```

2. **Run databases only when developing backend**:
   ```bash
   docker-compose up postgres mongodb
   # Run services in IDE for debugging
   ```

3. **Disable services you're not testing**:
   - Comment out services in `docker-compose.yml`
   - Or use `docker-compose up service1 service2`

4. **Use Docker logs efficiently**:
   ```bash
   # Follow logs for specific service only
   docker-compose logs -f --tail=50 payment-service
   ```

---

## 🎓 Next Steps

1. ✅ **All services running** → Test basic API endpoints
2. ✅ **APIs working** → Test payment flow end-to-end
3. ✅ **Payment flow works** → Test face enrollment and verification
4. ✅ **Biometric works** → Test blockchain recording
5. ✅ **Everything local works** → Deploy to AWS

---

## 🆘 Get Help

### Check Service Status
```bash
docker-compose ps
docker-compose logs --tail=50 service-name
```

### Common Issues
- **Port conflicts**: Change ports in `docker-compose.yml`
- **Memory issues**: Increase Docker Desktop memory limit
- **Build fails**: Run `docker-compose build --no-cache`
- **Database connection**: Check `.env` file and wait for health checks

### Useful Links
- Payment Service API: http://localhost:8080/swagger-ui.html
- Biometric Service API: http://localhost:8001/docs
- MongoDB Express (optional): Install separately
- PostgreSQL Admin (optional): Use DBeaver or pgAdmin

---

## ✨ Quick Reference

| Service | Port | Health Check | Swagger/Docs |
|---------|------|--------------|--------------|
| Payment Service | 8080 | http://localhost:8080/api/v1/actuator/health | http://localhost:8080/swagger-ui.html |
| Biometric Service | 8001 | http://localhost:8001/health | http://localhost:8001/docs |
| Onchain Relay | 3001 | http://localhost:3001/health | - |
| API Gateway | 80 | http://localhost/api/payment/actuator/health | - |
| Admin Panel | 3000 | http://localhost:3000 | - |
| Blockchain Dashboard | 3002 | http://localhost:3002 | - |
| PostgreSQL | 5432 | - | - |
| MongoDB | 27017 | - | - |

---

**Happy Testing! 🚀**
