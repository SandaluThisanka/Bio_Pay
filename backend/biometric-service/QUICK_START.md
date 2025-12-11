# BioPay Biometric Service - Quick Start Guide

## 🚀 Getting Started in 5 Minutes

### Step 1: Install Dependencies

#### Windows
```powershell
# Install Python 3.11+
winget install Python.Python.3.11

# Install Visual Studio Build Tools (required for dlib)
# Download from: https://visualstudio.microsoft.com/downloads/
# Select "Desktop development with C++"

# Create virtual environment
python -m venv venv
.\venv\Scripts\activate

# Install requirements
pip install -r requirements.txt
```

#### Linux (Ubuntu/Debian)
```bash
# Install system dependencies
sudo apt-get update
sudo apt-get install -y python3.11 python3-pip python3-venv \
    build-essential cmake libopenblas-dev liblapack-dev \
    libx11-dev libgtk-3-dev

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install requirements
pip install -r requirements.txt
```

#### macOS
```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install dependencies
brew install python@3.11 cmake

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install requirements
pip install -r requirements.txt
```

### Step 2: Setup MongoDB

#### Option 1: Docker (Recommended)
```bash
docker run -d -p 27017:27017 --name mongodb mongo:latest
```

#### Option 2: Local Installation
- Download from: https://www.mongodb.com/try/download/community
- Install and start MongoDB service

### Step 3: Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit .env file with your settings
# Minimal required settings:
# - MONGODB_URL=mongodb://localhost:27017
# - MONGODB_DATABASE=biopay_biometric
```

### Step 4: Run the Service

```bash
# Activate virtual environment (if not already)
# Windows: .\venv\Scripts\activate
# Linux/Mac: source venv/bin/activate

# Start the service
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8001
```

### Step 5: Test the Service

Open your browser and visit:
- **API Documentation**: http://localhost:8001/docs
- **Health Check**: http://localhost:8001/health
- **Metrics**: http://localhost:8001/metrics

## 📝 Quick API Test

### Test with cURL

#### 1. Health Check
```bash
curl http://localhost:8001/health
```

#### 2. Enroll a Face (you need a base64 image)
```bash
curl -X POST http://localhost:8001/biometric/enroll \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "image_base64": "data:image/jpeg;base64,YOUR_BASE64_IMAGE_HERE"
  }'
```

#### 3. Verify a Face
```bash
curl -X POST http://localhost:8001/biometric/verify \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "image_base64": "data:image/jpeg;base64,YOUR_BASE64_IMAGE_HERE",
    "require_liveness": true
  }'
```

### Test with Python
```python
import requests
import base64

# Read an image and convert to base64
with open("face_image.jpg", "rb") as f:
    image_data = base64.b64encode(f.read()).decode()
    image_base64 = f"data:image/jpeg;base64,{image_data}"

# Enroll face
response = requests.post(
    "http://localhost:8001/biometric/enroll",
    json={
        "user_id": 1,
        "image_base64": image_base64
    }
)
print(response.json())

# Verify face
response = requests.post(
    "http://localhost:8001/biometric/verify",
    json={
        "user_id": 1,
        "image_base64": image_base64,
        "require_liveness": True
    }
)
print(response.json())
```

## 🔧 Troubleshooting

### Issue: "No module named 'dlib'"
**Solution:**
- Windows: Install Visual Studio Build Tools first
- Linux: `sudo apt-get install build-essential cmake`
- macOS: `brew install cmake`
- Then: `pip install dlib`

### Issue: "Connection refused to MongoDB"
**Solution:**
- Check MongoDB is running: `mongod --version`
- Start MongoDB: `sudo systemctl start mongod` (Linux) or `docker start mongodb` (Docker)
- Verify connection string in `.env`

### Issue: "Face not detected"
**Solution:**
- Ensure good lighting
- Face should be clearly visible
- Only one face in the frame
- Face should be at least 100x100 pixels
- Image should not be too blurry

### Issue: "Liveness check failed"
**Solution:**
- Don't use printed photos
- Don't use screen captures
- Ensure proper lighting
- Camera should be in focus
- Face should be at natural angle

## 📚 Next Steps

1. **Read the full documentation**: Check `README_IMPLEMENTATION.md`
2. **Explore API docs**: Visit http://localhost:8001/docs
3. **Configure settings**: Adjust `.env` for your needs
4. **Setup S3 storage**: Add AWS credentials for image storage
5. **Integrate with Payment Service**: Connect to the main payment system

## 🎯 Key Features Implemented

✅ Face enrollment with quality checks
✅ Face verification with confidence scoring
✅ Liveness detection (5 different checks)
✅ Face search across enrolled users
✅ MongoDB for face encoding storage
✅ S3 for image storage
✅ Comprehensive API documentation
✅ Health and metrics endpoints
✅ Docker support

## 💡 Tips

- Start with `FACE_RECOGNITION_TOLERANCE=0.6` (balanced)
- Enable `DEBUG=True` during development
- Use good quality images (at least 640x480)
- Ensure proper lighting for face capture
- Test with real camera, not photos
- Monitor metrics endpoint for performance

## 🆘 Need Help?

- Check logs for detailed error messages
- Visit http://localhost:8001/docs for API documentation
- Review configuration in `.env`
- Ensure all dependencies are installed
- Check MongoDB connection

---

**Ready to go!** Your biometric service should now be running on http://localhost:8001
