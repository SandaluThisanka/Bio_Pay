# Integration Guide: Biometric Service ↔️ Payment Service

## 🔗 Overview

This guide explains how to integrate the Biometric Service with the Payment Service for seamless face-based authentication during payments.

## 🏗️ Architecture

```
┌─────────────────┐         ┌──────────────────┐         ┌─────────────────┐
│  Flutter User   │         │   Payment        │         │   Biometric     │
│     App         │────────▶│   Service        │────────▶│   Service       │
│                 │         │  (Spring Boot)   │         │   (FastAPI)     │
└─────────────────┘         └──────────────────┘         └─────────────────┘
                                    │                            │
                                    │                            │
                                    ▼                            ▼
                            ┌──────────────┐            ┌──────────────┐
                            │  PostgreSQL  │            │   MongoDB    │
                            └──────────────┘            └──────────────┘
```

## 📋 Integration Points

### 1. User Face Enrollment

**When**: During user registration or profile setup

**Flow**:
1. User captures face photo in Flutter app
2. App converts image to base64
3. App calls Payment Service: `POST /users/{userId}/link-face`
4. Payment Service calls Biometric Service: `POST /biometric/enroll`
5. Biometric Service returns face_id
6. Payment Service stores face_id in user record

**Payment Service Implementation**:

```java
@Service
public class BiometricIntegrationService {
    
    private final RestTemplate restTemplate;
    
    @Value("${biometric.service.url}")
    private String biometricServiceUrl;
    
    public BiometricEnrollResponse enrollUserFace(Long userId, String imageBase64) {
        String url = biometricServiceUrl + "/biometric/enroll";
        
        Map<String, Object> request = new HashMap<>();
        request.put("user_id", userId);
        request.put("image_base64", imageBase64);
        
        try {
            ResponseEntity<BiometricEnrollResponse> response = 
                restTemplate.postForEntity(url, request, BiometricEnrollResponse.class);
            
            if (response.getStatusCode().is2xxSuccessful()) {
                BiometricEnrollResponse body = response.getBody();
                if (body != null && body.isSuccess()) {
                    log.info("Face enrolled for user {}: faceId={}", 
                            userId, body.getFaceId());
                    return body;
                }
            }
            
            throw new BiometricEnrollmentException("Failed to enroll face");
            
        } catch (Exception e) {
            log.error("Error enrolling face for user {}: {}", userId, e.getMessage());
            throw new BiometricServiceException("Biometric service error", e);
        }
    }
}

// DTOs
@Data
public class BiometricEnrollResponse {
    private boolean success;
    private String message;
    private String faceId;
    private Long userId;
    private boolean livenessP passed;
    private Double livenessConfidence;
    private Double qualityScore;
}
```

### 2. Payment Verification

**When**: During payment transaction

**Flow**:
1. Merchant scans customer's face
2. Merchant app sends face to Payment Service: `POST /payments/verify`
3. Payment Service calls Biometric Service: `POST /biometric/verify`
4. Biometric Service validates face + liveness
5. If verified, Payment Service processes payment

**Payment Service Implementation**:

```java
@Service
public class PaymentVerificationService {
    
    @Autowired
    private BiometricIntegrationService biometricService;
    
    public PaymentVerifyResponse verifyAndCharge(PaymentVerifyRequest request) {
        // 1. Verify biometric
        BiometricVerifyResponse biometricResult = 
            biometricService.verifyUserFace(request.getUserId(), request.getFaceImage());
        
        if (!biometricResult.isVerified()) {
            throw new BiometricVerificationException(
                "Face verification failed: " + biometricResult.getMessage()
            );
        }
        
        // Check confidence threshold
        if (biometricResult.getConfidence() < 0.80) {
            throw new BiometricVerificationException(
                "Face match confidence too low: " + biometricResult.getConfidence()
            );
        }
        
        // Check liveness
        if (!biometricResult.isLivenessPassed()) {
            throw new BiometricVerificationException("Liveness check failed");
        }
        
        // 2. Process payment with Stripe
        return processPaymentWithStripe(request);
    }
}

// Biometric verification method
public BiometricVerifyResponse verifyUserFace(Long userId, String imageBase64) {
    String url = biometricServiceUrl + "/biometric/verify";
    
    Map<String, Object> request = new HashMap<>();
    request.put("user_id", userId);
    request.put("image_base64", imageBase64);
    request.put("require_liveness", true);
    
    try {
        ResponseEntity<BiometricVerifyResponse> response = 
            restTemplate.postForEntity(url, request, BiometricVerifyResponse.class);
        
        if (response.getStatusCode().is2xxSuccessful()) {
            return response.getBody();
        }
        
        throw new BiometricServiceException("Biometric service returned error");
        
    } catch (Exception e) {
        log.error("Error verifying face for user {}: {}", userId, e.getMessage());
        throw new BiometricServiceException("Biometric verification failed", e);
    }
}

@Data
public class BiometricVerifyResponse {
    private boolean success;
    private boolean verified;
    private String message;
    private Long userId;
    private Double confidence;
    private boolean livenessPassed;
    private Double livenessConfidence;
    private Double matchDistance;
}
```

### 3. Face Search (Optional - Admin/Merchant)

**When**: Merchant needs to identify unknown customer

**Flow**:
1. Merchant scans face
2. Merchant app calls: `POST /biometric/search`
3. Returns top matching users
4. Merchant confirms identity

## ⚙️ Configuration

### Payment Service `application.yml`

```yaml
biometric:
  service:
    url: http://biometric-service:8001
    timeout: 5000
    retry:
      max-attempts: 3
      backoff: 1000
  verification:
    min-confidence: 0.80
    require-liveness: true
```

### RestTemplate Configuration

```java
@Configuration
public class BiometricClientConfig {
    
    @Value("${biometric.service.url}")
    private String biometricServiceUrl;
    
    @Value("${biometric.service.timeout:5000}")
    private int timeout;
    
    @Bean
    public RestTemplate biometricRestTemplate() {
        RestTemplate restTemplate = new RestTemplate();
        
        // Configure timeouts
        HttpComponentsClientHttpRequestFactory factory = 
            new HttpComponentsClientHttpRequestFactory();
        factory.setConnectTimeout(timeout);
        factory.setReadTimeout(timeout);
        restTemplate.setRequestFactory(factory);
        
        // Add error handler
        restTemplate.setErrorHandler(new BiometricServiceErrorHandler());
        
        return restTemplate;
    }
}
```

## 🔒 Security Considerations

### 1. **Service-to-Service Authentication**

Add API key authentication:

```java
@Bean
public RestTemplate biometricRestTemplate() {
    RestTemplate restTemplate = new RestTemplate();
    
    // Add interceptor for API key
    restTemplate.getInterceptors().add((request, body, execution) -> {
        request.getHeaders().add("X-API-Key", biometricApiKey);
        return execution.execute(request, body);
    });
    
    return restTemplate;
}
```

### 2. **HTTPS/TLS**

Always use HTTPS in production:
```yaml
biometric:
  service:
    url: https://biometric-service.internal:8001
```

### 3. **Circuit Breaker**

Implement circuit breaker pattern:

```java
@Service
public class BiometricIntegrationService {
    
    @CircuitBreaker(name = "biometricService", fallbackMethod = "fallbackVerifyFace")
    @Retry(name = "biometricService")
    public BiometricVerifyResponse verifyUserFace(Long userId, String imageBase64) {
        // Call biometric service
    }
    
    public BiometricVerifyResponse fallbackVerifyFace(
            Long userId, String imageBase64, Exception e) {
        log.error("Biometric service unavailable, fallback triggered", e);
        throw new BiometricServiceUnavailableException(
            "Biometric verification temporarily unavailable"
        );
    }
}
```

## 📊 Error Handling

### Common Error Responses

#### 1. **No Face Detected**
```json
{
  "success": false,
  "message": "No face detected in image",
  "error": "..."
}
```
**Action**: Ask user to retake photo with face clearly visible

#### 2. **Liveness Check Failed**
```json
{
  "success": false,
  "verified": false,
  "message": "Liveness check failed",
  "liveness_passed": false
}
```
**Action**: Reject payment, ask for retry with live camera

#### 3. **Low Confidence Match**
```json
{
  "success": true,
  "verified": false,
  "confidence": 0.45,
  "message": "Face verification failed"
}
```
**Action**: Reject payment, possible wrong person

#### 4. **Service Unavailable**
```
Connection refused or timeout
```
**Action**: Use fallback authentication (PIN/OTP) or queue payment

### Exception Handling

```java
@ControllerAdvice
public class BiometricExceptionHandler {
    
    @ExceptionHandler(BiometricVerificationException.class)
    public ResponseEntity<ApiResponse<?>> handleVerificationFailure(
            BiometricVerificationException e) {
        return ResponseEntity
            .status(HttpStatus.UNAUTHORIZED)
            .body(ApiResponse.error("Biometric verification failed: " + e.getMessage()));
    }
    
    @ExceptionHandler(BiometricServiceException.class)
    public ResponseEntity<ApiResponse<?>> handleServiceError(
            BiometricServiceException e) {
        return ResponseEntity
            .status(HttpStatus.SERVICE_UNAVAILABLE)
            .body(ApiResponse.error("Biometric service error"));
    }
}
```

## 🧪 Testing Integration

### 1. **Unit Tests**

```java
@Test
public void testSuccessfulFaceVerification() {
    // Mock biometric service response
    BiometricVerifyResponse mockResponse = new BiometricVerifyResponse();
    mockResponse.setSuccess(true);
    mockResponse.setVerified(true);
    mockResponse.setConfidence(0.92);
    mockResponse.setLivenessPassed(true);
    
    when(biometricService.verifyUserFace(anyLong(), anyString()))
        .thenReturn(mockResponse);
    
    // Test payment verification
    PaymentVerifyResponse result = paymentService.verifyAndCharge(request);
    
    assertNotNull(result);
    assertEquals("SUCCESS", result.getStatus());
}
```

### 2. **Integration Tests**

```java
@SpringBootTest
@TestPropertySource(properties = {
    "biometric.service.url=http://localhost:8001"
})
public class BiometricIntegrationTest {
    
    @Autowired
    private BiometricIntegrationService biometricService;
    
    @Test
    public void testRealBiometricService() {
        String testImage = loadTestImage();
        
        BiometricEnrollResponse response = 
            biometricService.enrollUserFace(1L, testImage);
        
        assertTrue(response.isSuccess());
        assertNotNull(response.getFaceId());
    }
}
```

## 📈 Monitoring

### Health Check Integration

```java
@Component
public class BiometricServiceHealthIndicator implements HealthIndicator {
    
    @Autowired
    private RestTemplate biometricRestTemplate;
    
    @Value("${biometric.service.url}")
    private String biometricServiceUrl;
    
    @Override
    public Health health() {
        try {
            ResponseEntity<Map> response = biometricRestTemplate
                .getForEntity(biometricServiceUrl + "/health", Map.class);
            
            if (response.getStatusCode().is2xxSuccessful()) {
                return Health.up()
                    .withDetail("biometric-service", "UP")
                    .build();
            }
        } catch (Exception e) {
            return Health.down()
                .withDetail("biometric-service", "DOWN")
                .withDetail("error", e.getMessage())
                .build();
        }
        
        return Health.down().build();
    }
}
```

## 🚀 Deployment

### Docker Compose

```yaml
version: '3.8'

services:
  payment-service:
    build: ./payment-service
    ports:
      - "8080:8080"
    environment:
      - BIOMETRIC_SERVICE_URL=http://biometric-service:8001
    depends_on:
      - biometric-service
      - postgres
  
  biometric-service:
    build: ./biometric-service
    ports:
      - "8001:8001"
    environment:
      - MONGODB_URL=mongodb://mongodb:27017
    depends_on:
      - mongodb
  
  postgres:
    image: postgres:15
    environment:
      - POSTGRES_DB=biopay
      - POSTGRES_USER=biopay
      - POSTGRES_PASSWORD=biopay123
  
  mongodb:
    image: mongo:latest
    ports:
      - "27017:27017"
```

## ✅ Checklist

- [ ] Configure biometric service URL in application.yml
- [ ] Implement BiometricIntegrationService
- [ ] Add error handling for biometric failures
- [ ] Implement circuit breaker pattern
- [ ] Add retry logic
- [ ] Configure timeout values
- [ ] Add health check integration
- [ ] Implement fallback authentication
- [ ] Add logging for biometric operations
- [ ] Test integration end-to-end
- [ ] Setup monitoring alerts
- [ ] Document API errors for frontend teams

## 📝 API Summary

### Enrollment
```
POST http://biometric-service:8001/biometric/enroll
Body: { "user_id": 123, "image_base64": "..." }
```

### Verification
```
POST http://biometric-service:8001/biometric/verify
Body: { "user_id": 123, "image_base64": "...", "require_liveness": true }
```

### Search
```
POST http://biometric-service:8001/biometric/search
Body: { "image_base64": "...", "search_type": "user", "top_k": 5 }
```

### Health
```
GET http://biometric-service:8001/health
```

---

This integration enables secure, face-based authentication for the BioPay payment system! 🎉
