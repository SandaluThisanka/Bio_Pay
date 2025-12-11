# Windows Installation Guide - BioPay Biometric Service

## 🪟 Prerequisites for Windows

### Required Software

1. **Python 3.9 - 3.11** (3.12 not fully supported by dlib)
   - Download from: https://www.python.org/downloads/
   - ✅ **Important**: Check "Add Python to PATH" during installation

2. **Visual Studio Build Tools** (Required for dlib and face-recognition)
   - Download: https://visualstudio.microsoft.com/downloads/
   - Select: "Desktop development with C++"
   - Or install via command:
   ```powershell
   # Using Chocolatey
   choco install visualstudio2022buildtools --package-parameters "--add Microsoft.VisualStudio.Workload.VCTools"
   ```

3. **CMake** (Required for dlib)
   ```powershell
   # Using Chocolatey
   choco install cmake
   
   # Or download from: https://cmake.org/download/
   ```

---

## 🚀 Installation Steps

### Step 1: Check Python Version

```powershell
python --version
# Should show: Python 3.9.x, 3.10.x, or 3.11.x
```

If Python 3.12, install Python 3.11:
```powershell
winget install Python.Python.3.11
```

### Step 2: Create Virtual Environment

```powershell
cd backend\biometric-service

# Create virtual environment
python -m venv venv

# Activate it
.\venv\Scripts\activate

# Upgrade pip
python -m pip install --upgrade pip
```

### Step 3: Install Dependencies (Specific Order)

#### Option A: Automated Installation (Recommended)

```powershell
# Install in specific order to avoid conflicts
pip install wheel setuptools

# Install numpy first (required by other packages)
pip install numpy==1.26.3

# Install Pillow (use latest compatible version)
pip install Pillow

# Install OpenCV
pip install opencv-python==4.9.0.80

# Install dlib (this takes time)
pip install dlib

# Install face-recognition
pip install face-recognition==1.3.0

# Install remaining dependencies
pip install -r requirements.txt
```

#### Option B: If dlib Installation Fails

dlib can be tricky on Windows. Try these solutions:

**Solution 1: Use Pre-built Wheel**

```powershell
# Download pre-built dlib wheel
pip install https://github.com/jloh02/dlib/releases/download/v19.22/dlib-19.22.99-cp311-cp311-win_amd64.whl
# Adjust cp311 to match your Python version (cp39, cp310, cp311)

# Then install face-recognition
pip install face-recognition==1.3.0
```

**Solution 2: Use CMake**

```powershell
# Install CMake first
choco install cmake

# Set environment variable
$env:CMAKE_ARGS="-DCMAKE_BUILD_TYPE=Release"

# Install dlib
pip install dlib --no-cache-dir
```

**Solution 3: Reduce dlib Version**

```powershell
pip install dlib==19.22.0
pip install face-recognition==1.3.0
```

### Step 4: Verify Installation

```powershell
# Test imports
python -c "import face_recognition; print('✅ face_recognition works')"
python -c "import cv2; print('✅ opencv works')"
python -c "import PIL; print('✅ Pillow works')"
python -c "import fastapi; print('✅ FastAPI works')"
```

---

## 🔧 Troubleshooting

### Issue 1: "error: Microsoft Visual C++ 14.0 or greater is required"

**Solution:**
```powershell
# Install Visual Studio Build Tools
# Download from: https://visualstudio.microsoft.com/downloads/
# Select "Desktop development with C++" workload

# Or use Chocolatey
choco install visualstudio2022buildtools --package-parameters "--add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
```

### Issue 2: "CMake must be installed to build dlib"

**Solution:**
```powershell
# Install CMake
choco install cmake

# Add to PATH manually if needed
$env:Path += ";C:\Program Files\CMake\bin"

# Restart PowerShell and try again
```

### Issue 3: Pillow Build Error

**Solution:**
```powershell
# Update pip and setuptools
python -m pip install --upgrade pip setuptools wheel

# Install Pillow binary (no source build)
pip install Pillow --only-binary :all:

# Or use latest version
pip install Pillow --upgrade
```

### Issue 4: numpy Version Conflict

**Solution:**
```powershell
# Uninstall all numpy versions
pip uninstall numpy -y

# Install specific compatible version
pip install numpy==1.26.3
```

### Issue 5: face_recognition Installation Fails

**Solution:**
```powershell
# Install dependencies separately first
pip install numpy scipy Pillow

# Install dlib with verbose output to see errors
pip install dlib -v

# Then install face_recognition
pip install face-recognition
```

---

## 📦 Alternative: Use Conda (Easier on Windows)

Conda handles C++ dependencies better on Windows:

```powershell
# Install Miniconda
# Download from: https://docs.conda.io/en/latest/miniconda.html

# Create environment
conda create -n biopay python=3.11
conda activate biopay

# Install dependencies via conda-forge
conda install -c conda-forge dlib
conda install -c conda-forge opencv
pip install face-recognition

# Install remaining requirements
pip install -r requirements.txt
```

---

## 🐳 Alternative: Use Docker (Recommended for Production)

Skip Windows compilation issues entirely:

```powershell
# Install Docker Desktop
# Download from: https://www.docker.com/products/docker-desktop

# Build and run
docker build -t biopay-biometric .
docker run -p 8001:8001 biopay-biometric
```

---

## ✅ Quick Start Script

Save as `install-windows.ps1`:

```powershell
# BioPay Biometric Service - Windows Installation Script

Write-Host "🚀 Installing BioPay Biometric Service..." -ForegroundColor Green

# Check Python version
$pythonVersion = python --version 2>&1
Write-Host "Python version: $pythonVersion"

if ($pythonVersion -notmatch "3\.(9|10|11)") {
    Write-Host "❌ Python 3.9-3.11 required. Please install correct version." -ForegroundColor Red
    exit 1
}

# Create virtual environment
Write-Host "`n📦 Creating virtual environment..."
python -m venv venv
.\venv\Scripts\activate

# Upgrade pip
Write-Host "`n⬆️  Upgrading pip..."
python -m pip install --upgrade pip wheel setuptools

# Install dependencies in order
Write-Host "`n📚 Installing dependencies..."

Write-Host "Installing numpy..."
pip install numpy==1.26.3

Write-Host "Installing Pillow..."
pip install Pillow

Write-Host "Installing OpenCV..."
pip install opencv-python==4.9.0.80

Write-Host "Installing dlib (this may take 5-10 minutes)..."
pip install dlib

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ dlib installation failed. Trying pre-built wheel..." -ForegroundColor Yellow
    pip install https://github.com/jloh02/dlib/releases/download/v19.22/dlib-19.22.99-cp311-cp311-win_amd64.whl
}

Write-Host "Installing face-recognition..."
pip install face-recognition==1.3.0

Write-Host "Installing remaining dependencies..."
pip install -r requirements.txt

# Test installation
Write-Host "`n✅ Testing installation..."
python -c "import face_recognition; print('✅ face_recognition')"
python -c "import cv2; print('✅ opencv')"
python -c "import fastapi; print('✅ fastapi')"

Write-Host "`n🎉 Installation complete!" -ForegroundColor Green
Write-Host "Run 'python run.py' to start the service"
```

Run it:
```powershell
.\install-windows.ps1
```

---

## 🎯 Minimal Installation (Development Only)

If you want to test without face recognition:

```powershell
# Install only web framework
pip install fastapi uvicorn[standard] pydantic pydantic-settings
pip install motor pymongo python-dotenv

# Start service (face recognition features won't work)
uvicorn app.main:app --reload
```

---

## 🔍 Verify Installation

```powershell
# Run test script
python -c "
from app.services.face_service import FaceRecognitionService
from app.services.liveness_detector import LivenessDetector
print('✅ All modules loaded successfully')
"
```

---

## 📊 Installation Time Estimates

| Component | Time | Notes |
|-----------|------|-------|
| Python | 2 min | If not installed |
| VS Build Tools | 10-15 min | One-time setup |
| Virtual Environment | 1 min | - |
| numpy, Pillow, OpenCV | 2-3 min | Fast |
| dlib | 5-15 min | Compiles from source |
| face-recognition | 1 min | - |
| Other packages | 2-3 min | - |
| **Total** | **20-40 min** | First-time setup |

---

## 🆘 Still Having Issues?

### Option 1: Use Python 3.11

Most compatible with all dependencies:
```powershell
winget install Python.Python.3.11
# Then retry installation
```

### Option 2: Use WSL2 (Windows Subsystem for Linux)

```powershell
# Enable WSL2
wsl --install

# Inside WSL2 (Ubuntu)
sudo apt-get update
sudo apt-get install python3.11 python3-pip build-essential cmake
pip install -r requirements.txt
# Works perfectly!
```

### Option 3: Contact Support

If all else fails:
1. Check Python version: `python --version`
2. Check pip version: `pip --version`
3. Run: `pip list` and share output
4. Share full error message

---

## ✅ Success Checklist

- [ ] Python 3.9-3.11 installed
- [ ] Visual Studio Build Tools installed
- [ ] CMake installed (if needed)
- [ ] Virtual environment created and activated
- [ ] All dependencies installed successfully
- [ ] Test imports pass
- [ ] Service starts without errors

---

**Once installed, proceed with the Quick Start Guide!** 🎉
