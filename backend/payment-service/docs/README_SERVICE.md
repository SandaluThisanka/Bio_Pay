# Payment Service

Spring Boot microservice for handling biometric-based payments, merchant onboarding, and Stripe integration.

## Features

- **User Management**
  - User registration and authentication
  - Card tokenization and linking (Stripe)
  - Face biometric enrollment

- **Merchant Management**
  - Merchant registration
  - Stripe Connect Express onboarding
  - Balance tracking
  - Withdrawal management

- **Payment Processing**
  - Biometric-verified payments
  - Stripe payment intents
  - Transaction tracking
  - Refund processing

- **Withdrawals**
  - Merchant payout requests
  - Stripe transfers to merchant accounts
  - Withdrawal approval workflow

## Tech Stack

- **Framework:** Spring Boot 3.5.7
- **Language:** Java 21
- **Database:** PostgreSQL 15+
- **Payment Gateway:** Stripe SDK
- **Security:** Spring Security + JWT
- **ORM:** Spring Data JPA + Hibernate

## Prerequisites

- Java 21+
- Maven 3.8+
- PostgreSQL 15+
- Stripe Account (Test Mode)

## Configuration

Create a `.env` file in the root directory:

```env
# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=biopay_payment
DB_USERNAME=postgres
DB_PASSWORD=postgres

# Server
SERVER_PORT=8080

# JWT
JWT_SECRET=your-secret-key-change-in-production
JWT_EXPIRATION=86400000
JWT_REFRESH_EXPIRATION=604800000

# Stripe
STRIPE_API_KEY=sk_test_your_stripe_key
STRIPE_WEBHOOK_SECRET=whsec_your_webhook_secret

# Biometric Service
BIOMETRIC_SERVICE_URL=http://localhost:8001
BIOMETRIC_SERVICE_TIMEOUT=30000

# Banking Service Integration
BANKING_SERVICE_URL=http://localhost:5000
BANKING_SERVICE_TIMEOUT=10000
BIOPAY_PLATFORM_TOKEN=your-platform-payment-token
```

## Database Setup

```sql
CREATE DATABASE biopay_payment;
```

Tables will be created automatically by Hibernate on first run.

## Build & Run

### Using Maven

```bash
# Build
mvn clean install

# Run
mvn spring-boot:run
```

### Using JAR

```bash
# Build JAR
mvn clean package

# Run JAR
java -jar target/payment-service-0.0.1-SNAPSHOT.jar
```

## API Endpoints

### Health Check
```
GET /api/v1/health
```

### User APIs
```
POST /api/v1/users/register
POST /api/v1/users/login
POST /api/v1/users/{userId}/link-card
POST /api/v1/users/{userId}/link-face
GET  /api/v1/users/{userId}
```

### Merchant APIs
```
POST /api/v1/merchants/register
POST /api/v1/merchants/login
POST /api/v1/merchants/{merchantId}/onboard
POST /api/v1/merchants/{merchantId}/complete-onboarding
POST /api/v1/merchants/{merchantId}/link-face
GET  /api/v1/merchants/{merchantId}
```

### Payment APIs
```
POST /api/v1/payments/initiate
POST /api/v1/payments/verify
GET  /api/v1/payments/{transactionId}
GET  /api/v1/payments/user/{userId}
GET  /api/v1/payments/merchant/{merchantId}
POST /api/v1/payments/{transactionId}/refund
```

### Withdrawal APIs
```
POST /api/v1/withdrawals/request
GET  /api/v1/withdrawals/{withdrawalId}
GET  /api/v1/withdrawals/merchant/{merchantId}
GET  /api/v1/withdrawals/all
POST /api/v1/withdrawals/{withdrawalId}/approve
POST /api/v1/withdrawals/{withdrawalId}/cancel
```

## Testing with Stripe Test Mode

### Test Cards
- Success: `4242 4242 4242 4242`
- Decline: `4000 0000 0000 0002`
- Insufficient funds: `4000 0000 0000 9995`

Use any future expiry date, any 3-digit CVC, and any postal code.

## Architecture

```
┌─────────────────┐
│   Controllers   │  ← REST API Layer
└────────┬────────┘
         │
┌────────▼────────┐
│    Services     │  ← Business Logic
└────────┬────────┘
         │
┌────────▼────────┐
│  Repositories   │  ← Data Access
└────────┬────────┘
         │
┌────────▼────────┐
│   PostgreSQL    │  ← Database
└─────────────────┘

External Integrations:
├── Stripe API (Payments & Connect)
└── Biometric Service (Face Verification)
```

## Payment Flow

### Updated Payment Processing (Banking API Integration)

1. **Payment Initiation**
   - User initiates payment → Transaction created (PENDING)
   - Validates user's card linkage and face enrollment
   - Validates merchant's card linkage

2. **Biometric Verification**
   - Merchant scans user's face → Sent to Payment Service
   - Payment Service verifies face with Biometric Service

3. **Payment Processing (3 Steps)**
   - **Step 1:** Transfer full amount from User → Merchant (via Banking API)
   - **Step 2:** Transfer 3% platform fee from Merchant → BioPay Platform (via Banking API)
   - **Step 3:** Update merchant balance with net amount (97%)

4. **Transaction Complete**
   - Transaction status: COMPLETED
   - Merchant receives 97% of payment
   - BioPay platform collects 3% fee

### Example Payment Breakdown
- **Transaction Amount:** 10,000 LKR
- **User Pays:** 10,000 LKR
- **Merchant Receives:** 9,700 LKR (97%)
- **Platform Fee:** 300 LKR (3%)

**See `BANKING_API_INTEGRATION.md` for detailed documentation.**

## Withdrawal Flow

1. Merchant requests withdrawal
2. System checks available balance
3. Create Stripe Transfer to merchant's Connect account
4. Update merchant balance
5. Mark withdrawal as COMPLETED

## Development

### Project Structure
```
src/main/java/com/biopay/paymentservice/
├── config/          # Configuration classes
├── controller/      # REST controllers
├── dto/             # Data Transfer Objects
├── exception/       # Custom exceptions
├── model/           # JPA entities
├── repository/      # Data repositories
├── service/         # Business logic
└── util/            # Utility classes
```

### Adding New Features

1. Create entity in `model/`
2. Create repository in `repository/`
3. Create DTOs in `dto/`
4. Implement service in `service/`
5. Create controller in `controller/`

## Monitoring

- Health Check: `http://localhost:8080/api/v1/health`
- Actuator: `http://localhost:8080/api/v1/actuator`

## Security

- JWT-based authentication
- Password encryption with BCrypt
- CORS configuration
- Rate limiting (planned)
- SQL injection protection (JPA)

## Error Handling

All errors return standardized JSON response:
```json
{
  "success": false,
  "message": "Error description",
  "data": null,
  "timestamp": "2025-11-14T10:30:00"
}
```

## License

Proprietary - BioPay System © 2025
