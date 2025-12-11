# BioPay Biometric Service

Advanced face recognition and verification service with liveness detection for the BioPay payment system.

## 🎯 Features

### Core Capabilities
- **Face Enrollment**: Register user and merchant faces with quality checks
- **Face Verification**: Authenticate users during payments
- **Liveness Detection**: Prevent spoofing attacks with multiple checks
- **Face Search**: Find similar faces across enrolled database
- **Quality Assessment**: Automatic image quality validation

### Liveness Detection Methods
1. **Sharpness Analysis**: Laplacian variance to detect blurry images
2. **Brightness Check**: Optimal lighting validation
3. **Texture Analysis**: Local texture patterns for real vs. fake detection
4. **Color Distribution**: Natural skin tone variation analysis
5. **Moiré Pattern Detection**: Screen capture detection using FFT

### Security Features
- Encrypted face encoding storage (MongoDB)
- Secure image storage (AWS S3 with encryption)
- Configurable matching tolerance
- Verification logging and audit trail
- Multi-factor quality checks

## 🏗️ Architecture

```
biometric-service/
├── app/
│   ├── main.py                    # FastAPI application entry point
│   ├── config.py                  # Configuration management
│   ├── api/
│   │   ├── biometric.py          # API endpoints
│   │   └── schemas.py            # Pydantic models
│   ├── models/
│   │   ├── database.py           # MongoDB connection
│   │   └── face_model.py         # Data models
│   ├── services/
│   │   ├── face_service.py       # Face recognition logic
│   │   ├── liveness_detector.py  # Liveness detection
│   │   └── s3_service.py         # S3 storage
│   └── utils/
│       └── image_utils.py        # Image processing utilities
├── tests/                         # Unit tests
├── requirements.txt               # Python dependencies
├── Dockerfile                     # Container configuration
└── .env.example                   # Environment template
```

## 🚀 Quick Start

### Prerequisites
- Python 3.9+
- MongoDB 4.4+
- AWS Account (optional, for S3 storage)
- CMake and dlib dependencies

### Installation

1. **Clone the repository**
```bash
cd backend/biometric-service
```

2. **Create virtual environment**
```bash
python -m venv venv
# Windows
venv\Scripts\activate
# Linux/Mac
source venv/bin/activate
```

3. **Install dependencies**
```bash
pip install -r requirements.txt
```

4. **Install dlib (face recognition dependency)**
```bash
# Windows: Install Visual Studio C++ Build Tools first
pip install dlib

# Linux (Ubuntu/Debian)
sudo apt-get install build-essential cmake
pip install dlib

# macOS
brew install cmake
pip install dlib
```

5. **Configure environment**
```bash
cp .env.example .env
# Edit .env with your settings
```

6. **Start MongoDB**
```bash
# Using Docker
docker run -d -p 27017:27017 --name mongodb mongo:latest

# Or use local MongoDB installation
mongod
```

7. **Run the service**
```bash
python -m app.main
# Or using uvicorn
uvicorn app.main:app --reload --host 0.0.0.0 --port 8001
```

8. **Access API documentation**
- Swagger UI: http://localhost:8001/docs
- ReDoc: http://localhost:8001/redoc

## 📡 API Endpoints

### Face Enrollment
```http
POST /biometric/enroll
Content-Type: application/json

{
  "user_id": 123,
  "image_base64": "data:image/jpeg;base64,/9j/4AAQSkZJRg..."
}
```

**Response:**
```json
{
  "success": true,
  "message": "Face enrolled successfully for user",
  "face_id": "60f7b3b3b3b3b3b3b3b3b3b3",
  "user_id": 123,
  "liveness_passed": true,
  "liveness_confidence": 0.85,
  "quality_score": 0.75
}
```

### Face Verification
```http
POST /biometric/verify
Content-Type: application/json

{
  "user_id": 123,
  "image_base64": "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
  "require_liveness": true
}
```

**Response:**
```json
{
  "success": true,
  "verified": true,
  "message": "Face verified successfully",
  "user_id": 123,
  "confidence": 0.92,
  "liveness_passed": true,
  "liveness_confidence": 0.88,
  "match_distance": 0.35
}
```

### Face Search
```http
POST /biometric/search
Content-Type: application/json

{
  "image_base64": "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
  "search_type": "user",
  "top_k": 5,
  "min_confidence": 0.6
}
```

### Get User Face
```http
GET /biometric/user/123
```

### Delete Face
```http
DELETE /biometric/delete
Content-Type: application/json

{
  "user_id": 123
}
```

### Health Check
```http
GET /health
```

### Metrics
```http
GET /metrics
```

## ⚙️ Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `MONGODB_URL` | MongoDB connection string | `mongodb://localhost:27017` |
| `MONGODB_DATABASE` | Database name | `biopay_biometric` |
| `FACE_RECOGNITION_TOLERANCE` | Face matching tolerance (0-1) | `0.6` |
| `FACE_ENCODING_MODEL` | Model size: 'small' or 'large' | `large` |
| `ENABLE_LIVENESS_DETECTION` | Enable/disable liveness checks | `True` |
| `LIVENESS_MIN_SHARPNESS` | Minimum image sharpness | `50.0` |
| `LIVENESS_MIN_BRIGHTNESS` | Minimum brightness value | `40.0` |
| `LIVENESS_MAX_BRIGHTNESS` | Maximum brightness value | `220.0` |
| `AWS_ACCESS_KEY_ID` | AWS access key (optional) | - |
| `AWS_SECRET_ACCESS_KEY` | AWS secret key (optional) | - |
| `S3_BUCKET_NAME` | S3 bucket for images | `biopay-biometric-images` |

### Face Recognition Tolerance

- **0.4-0.5**: Very strict (may reject same person)
- **0.6**: Recommended (good balance)
- **0.7-0.8**: More lenient (may accept similar faces)

## 🧪 Testing

### Run Tests
```bash
pytest tests/ -v
```

### Test Coverage
```bash
pytest --cov=app tests/
```

### Manual Testing with cURL

**Enroll Face:**
```bash
curl -X POST http://localhost:8001/biometric/enroll \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "image_base64": "data:image/jpeg;base64,..."
  }'
```

**Verify Face:**
```bash
curl -X POST http://localhost:8001/biometric/verify \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "image_base64": "data:image/jpeg;base64,...",
    "require_liveness": true
  }'
```

## 🐳 Docker Deployment

### Build Image
```bash
docker build -t biopay-biometric-service .
```

### Run Container
```bash
docker run -d \
  -p 8001:8001 \
  --name biometric-service \
  -e MONGODB_URL=mongodb://host.docker.internal:27017 \
  biopay-biometric-service
```

### Docker Compose
```yaml
version: '3.8'
services:
  biometric-service:
    build: ./biometric-service
    ports:
      - "8001:8001"
    environment:
      - MONGODB_URL=mongodb://mongodb:27017
      - DEBUG=False
    depends_on:
      - mongodb
  
  mongodb:
    image: mongo:latest
    ports:
      - "27017:27017"
    volumes:
      - mongodb_data:/data/db

volumes:
  mongodb_data:
```

## 📊 Performance

### Benchmarks (Single Instance)
- Face Enrollment: ~200-500ms
- Face Verification: ~150-300ms
- Face Search (100 faces): ~300-600ms
- Liveness Detection: ~100-200ms

### Optimization Tips
1. Use `FACE_ENCODING_MODEL=small` for faster processing
2. Reduce image resolution before sending (max 1024x1024)
3. Disable liveness detection for low-risk scenarios
4. Use connection pooling for MongoDB
5. Cache frequently accessed face encodings

## 🔒 Security Best Practices

1. **Transport Security**: Always use HTTPS in production
2. **Database Encryption**: Enable MongoDB encryption at rest
3. **S3 Security**: Use IAM roles and bucket policies
4. **API Security**: Implement API keys or JWT authentication
5. **Rate Limiting**: Prevent abuse with request rate limits
6. **Input Validation**: Validate all image inputs
7. **Audit Logging**: Log all verification attempts

## 🐛 Troubleshooting

### Common Issues

**Issue: "No face detected in image"**
- Ensure face is clearly visible and well-lit
- Face should be at least 100x100 pixels
- Only one face should be in the frame

**Issue: "Liveness check failed"**
- Improve lighting conditions
- Ensure camera focus is sharp
- Don't use printed photos or screen images
- Face should be at a natural angle

**Issue: "MongoDB connection failed"**
- Check MongoDB is running: `mongod --version`
- Verify connection string in `.env`
- Ensure network connectivity

**Issue: "Face recognition library not found"**
- Install dlib: `pip install dlib`
- May need C++ compiler and CMake

## 📈 Monitoring

### Health Check
```bash
curl http://localhost:8001/health
```

### Metrics
```bash
curl http://localhost:8001/metrics
```

### Logs
```bash
# View logs
tail -f logs/biometric-service.log

# Docker logs
docker logs -f biometric-service
```

## 🔄 Integration with Payment Service

The biometric service integrates with the payment service for user verification during transactions:

```python
# Payment Service calls Biometric Service
POST /biometric/verify
{
  "user_id": 123,
  "image_base64": "...",
  "require_liveness": true
}

# If verified, proceed with payment
if response["verified"]:
    process_payment()
```

## 📝 License

This project is part of the BioPay system.

## 👥 Support

For issues or questions:
- Check documentation: http://localhost:8001/docs
- Review logs for error messages
- Verify environment configuration

## 🚀 Future Enhancements

- [ ] Multi-face enrollment per user
- [ ] Video-based liveness detection
- [ ] 3D depth sensing support
- [ ] Fingerprint integration
- [ ] Voice recognition
- [ ] Behavioral biometrics
- [ ] Edge device support
- [ ] Real-time video streaming verification
