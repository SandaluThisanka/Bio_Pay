# 🧠 Biometric Service

Face recognition and verification service for BioPay payment system.

## 🚀 Features

- Face registration and embedding generation
- Real-time face verification
- Secure face data storage
- Integration with Payment Service
- Health monitoring and metrics

## 🛠️ Tech Stack

- **Framework:** FastAPI
- **Face Recognition:** face_recognition library (dlib)
- **Database:** MongoDB
- **Storage:** AWS S3
- **Language:** Python 3.11+

## 📦 Installation

### Prerequisites
- Python 3.11+
- MongoDB
- CMake (for dlib)

### Setup

1. Create virtual environment:
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

2. Install dependencies:
```bash
pip install -r requirements.txt
```

3. Configure environment:
```bash
cp .env.example .env
# Edit .env with your configuration
```

4. Run the service:
```bash
uvicorn app.main:app --reload --port 8001
```

## 🧪 Testing

```bash
pytest tests/ -v --cov=app
```

## 📡 API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Root endpoint |
| `/health` | GET | Health check |
| `/metrics` | GET | Service metrics |
| `/api/v1/face/register` | POST | Register new face |
| `/api/v1/face/verify` | POST | Verify face |
| `/api/v1/face/{face_id}` | GET | Get face details |

## 🐳 Docker

Build image:
```bash
docker build -t biopay-biometric-service .
```

Run container:
```bash
docker run -p 8001:8001 --env-file .env biopay-biometric-service
```

## 📄 License

Proprietary - BioPay System
