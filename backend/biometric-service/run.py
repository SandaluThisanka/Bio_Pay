#!/usr/bin/env python3
"""
BioPay Biometric Service Startup Script
"""
import os
import sys
import subprocess
from pathlib import Path

def check_python_version():
    """Check if Python version is 3.9+"""
    if sys.version_info < (3, 9):
        print("❌ Python 3.9 or higher is required")
        print(f"Current version: {sys.version}")
        sys.exit(1)
    print(f"✅ Python version: {sys.version_info.major}.{sys.version_info.minor}")

def check_virtual_env():
    """Check if running in virtual environment"""
    if not hasattr(sys, 'real_prefix') and not (hasattr(sys, 'base_prefix') and sys.base_prefix != sys.prefix):
        print("⚠️  Warning: Not running in a virtual environment")
        print("   It's recommended to use a virtual environment")
        response = input("Continue anyway? (y/n): ")
        if response.lower() != 'y':
            sys.exit(0)

def check_env_file():
    """Check if .env file exists"""
    env_file = Path(".env")
    if not env_file.exists():
        print("⚠️  .env file not found")
        print("Creating from .env.example...")
        
        example_file = Path(".env.example")
        if example_file.exists():
            import shutil
            shutil.copy(example_file, env_file)
            print("✅ .env file created")
            print("   Please edit .env with your settings")
        else:
            print("❌ .env.example not found")
            sys.exit(1)

def check_dependencies():
    """Check if required packages are installed"""
    print("\nChecking dependencies...")
    
    required_packages = [
        'fastapi',
        'uvicorn',
        'motor',
        'face_recognition',
        'cv2'
    ]
    
    missing = []
    for package in required_packages:
        try:
            if package == 'cv2':
                __import__('cv2')
            else:
                __import__(package)
            print(f"✅ {package}")
        except ImportError:
            print(f"❌ {package} not found")
            missing.append(package)
    
    if missing:
        print(f"\n❌ Missing packages: {', '.join(missing)}")
        print("\nInstall dependencies with:")
        print("  pip install -r requirements.txt")
        sys.exit(1)

def check_mongodb():
    """Check MongoDB connection"""
    print("\nChecking MongoDB connection...")
    try:
        from pymongo import MongoClient
        from dotenv import load_dotenv
        
        load_dotenv()
        mongodb_url = os.getenv('MONGODB_URL', 'mongodb://localhost:27017')
        
        client = MongoClient(mongodb_url, serverSelectionTimeoutMS=2000)
        client.admin.command('ping')
        print(f"✅ MongoDB connected at {mongodb_url}")
        client.close()
        return True
    except Exception as e:
        print(f"⚠️  MongoDB connection failed: {e}")
        print("   Make sure MongoDB is running")
        print("   Quick start: docker run -d -p 27017:27017 mongo:latest")
        return False

def main():
    """Main startup function"""
    print("=" * 60)
    print("🚀 BioPay Biometric Service Startup")
    print("=" * 60)
    
    # Pre-flight checks
    check_python_version()
    check_virtual_env()
    check_env_file()
    check_dependencies()
    mongodb_ok = check_mongodb()
    
    if not mongodb_ok:
        response = input("\nMongoDB not connected. Start anyway? (y/n): ")
        if response.lower() != 'y':
            sys.exit(0)
    
    print("\n" + "=" * 60)
    print("🎉 All checks passed! Starting service...")
    print("=" * 60)
    print()
    print("📍 Service will be available at:")
    print("   - API: http://localhost:8001")
    print("   - Docs: http://localhost:8001/docs")
    print("   - Health: http://localhost:8001/health")
    print()
    print("Press Ctrl+C to stop the service")
    print("=" * 60)
    print()
    
    # Start uvicorn
    try:
        subprocess.run([
            sys.executable, "-m", "uvicorn",
            "app.main:app",
            "--reload",
            "--host", "0.0.0.0",
            "--port", "8001",
            "--log-level", "info"
        ])
    except KeyboardInterrupt:
        print("\n\n✅ Service stopped gracefully")
        sys.exit(0)

if __name__ == "__main__":
    main()
