# 🧪 Tests Module

Unit and integration tests for the Biometric Service.

## Overview

This module contains all test suites for the Biometric Service. Tests are organized by module and use pytest framework with async support.

## 📁 Structure

```
tests/
├── __init__.py                  # Module initialization
├── conftest.py                 # Shared fixtures
├── test_api/
│   ├── test_face_endpoints.py  # Face API tests
│   ├── test_health_endpoints.py # Health endpoint tests
│   └── test_errors.py          # Error handling tests
├── test_services/
│   ├── test_face_service.py    # Face service tests
│   ├── test_recognition.py     # Recognition service tests
│   └── test_verification.py    # Verification service tests
├── test_utils/
│   ├── test_image_utils.py     # Image utility tests
│   ├── test_validators.py      # Validation tests
│   └── test_security.py        # Security utility tests
├── test_models/
│   └── test_schemas.py         # Model validation tests
├── fixtures/
│   ├── sample_images/          # Test images
│   ├── mock_data.py            # Mock data generators
│   └── mock_services.py        # Mock service implementations
└── integration/
    ├── test_face_workflow.py    # End-to-end workflows
    └── test_payment_integration.py # Payment service integration
```

## 🏗️ Test Structure

### Conftest.py (Shared Fixtures)

```python
# tests/conftest.py
import pytest
from fastapi.testclient import TestClient
from app.main import app

@pytest.fixture
def client():
    """FastAPI test client"""
    return TestClient(app)

@pytest.fixture
async def async_client():
    """Async test client"""
    async with AsyncClient(app=app, base_url="http://test") as ac:
        yield ac

@pytest.fixture
def sample_image():
    """Load sample test image"""
    return load_image_from_fixtures("sample_face.jpg")

@pytest.fixture
async def face_service():
    """Face service instance"""
    service = FaceService()
    yield service
    await service.close()

@pytest.fixture
def mock_mongodb(monkeypatch):
    """Mock MongoDB connection"""
    mock_db = MagicMock()
    monkeypatch.setattr("app.db.connection", mock_db)
    return mock_db
```

## 📝 Test Examples

### API Tests

**File:** `tests/test_api/test_face_endpoints.py`

```python
import pytest
from fastapi.testclient import TestClient

class TestFaceEndpoints:
    """Test face-related endpoints"""
    
    def test_register_face_success(self, client, sample_image):
        """Test successful face registration"""
        response = client.post(
            "/api/v1/faces/register",
            files={"image": ("face.jpg", sample_image)},
            data={"user_id": "user_123"}
        )
        assert response.status_code == 201
        assert response.json()["face_id"].startswith("face_")
    
    def test_register_face_invalid_image(self, client):
        """Test face registration with invalid image"""
        response = client.post(
            "/api/v1/faces/register",
            files={"image": ("test.txt", b"not an image")},
            data={"user_id": "user_123"}
        )
        assert response.status_code == 400
    
    def test_get_face_success(self, client):
        """Test successful face retrieval"""
        response = client.get("/api/v1/faces/face_123")
        assert response.status_code == 200
    
    def test_get_face_not_found(self, client):
        """Test retrieval of non-existent face"""
        response = client.get("/api/v1/faces/face_nonexistent")
        assert response.status_code == 404
    
    def test_verify_face_success(self, client, sample_image):
        """Test successful face verification"""
        response = client.post(
            "/api/v1/faces/verify",
            files={"image": ("test.jpg", sample_image)},
            data={"face_id": "face_123"}
        )
        assert response.status_code == 200
        assert "match" in response.json()
        assert "confidence" in response.json()
```

### Service Tests

**File:** `tests/test_services/test_face_service.py`

```python
import pytest

class TestFaceService:
    """Test FaceService business logic"""
    
    @pytest.mark.asyncio
    async def test_register_face(self, face_service, sample_image):
        """Test face registration"""
        result = await face_service.register_face(
            user_id="user_123",
            image=sample_image,
            label="primary"
        )
        
        assert result.face_id.startswith("face_")
        assert result.user_id == "user_123"
        assert result.label == "primary"
        assert result.embedding is not None
        assert len(result.embedding) == 128
    
    @pytest.mark.asyncio
    async def test_list_user_faces(self, face_service):
        """Test listing user faces"""
        faces = await face_service.list_user_faces("user_123")
        
        assert isinstance(faces, list)
        for face in faces:
            assert face.user_id == "user_123"
    
    @pytest.mark.asyncio
    async def test_delete_face(self, face_service):
        """Test face deletion"""
        deleted = await face_service.delete_face("face_123")
        
        assert deleted == True
        
        # Verify deleted
        result = await face_service.get_face("face_123")
        assert result is None
```

### Utility Tests

**File:** `tests/test_utils/test_validators.py`

```python
import pytest
from utils.validators import Validators

class TestValidators:
    """Test validation utilities"""
    
    def test_validate_user_id_valid(self):
        """Test valid user IDs"""
        assert Validators.validate_user_id("user_123") == True
        assert Validators.validate_user_id("john_doe_1") == True
    
    def test_validate_user_id_invalid(self):
        """Test invalid user IDs"""
        assert Validators.validate_user_id("") == False
        assert Validators.validate_user_id("user 123") == False  # Contains space
        assert Validators.validate_user_id("ab") == False  # Too short
    
    def test_validate_confidence(self):
        """Test confidence validation"""
        assert Validators.validate_confidence(0.5) == True
        assert Validators.validate_confidence(0.0) == True
        assert Validators.validate_confidence(1.0) == True
        assert Validators.validate_confidence(1.5) == False
        assert Validators.validate_confidence(-0.1) == False
```

## 🧩 Mock Data

**File:** `tests/fixtures/mock_data.py`

```python
from datetime import datetime
from models.face import Face

class MockDataGenerator:
    """Generate mock data for tests"""
    
    @staticmethod
    def create_mock_face(
        user_id: str = "user_123",
        face_id: str = "face_abc123"
    ) -> Face:
        """Create mock face document"""
        return Face(
            face_id=face_id,
            user_id=user_id,
            embedding=[0.1, 0.2, ...],  # 128 floats
            image_url="s3://bucket/faces/face_abc123/2025-11-12.jpg",
            label="primary",
            confidence=0.95,
            created_at=datetime.utcnow(),
            updated_at=datetime.utcnow()
        )
    
    @staticmethod
    def create_mock_embedding():
        """Create mock embedding vector"""
        return [0.1 * i / 128 for i in range(128)]
```

## 🧪 Running Tests

### Run All Tests
```bash
pytest tests/ -v
```

### Run Specific Test File
```bash
pytest tests/test_api/test_face_endpoints.py -v
```

### Run Specific Test
```bash
pytest tests/test_api/test_face_endpoints.py::TestFaceEndpoints::test_register_face_success -v
```

### Run with Coverage
```bash
pytest tests/ --cov=app --cov-report=html
```

### Run Only Async Tests
```bash
pytest tests/ -m asyncio -v
```

### Run with Logging
```bash
pytest tests/ -v --log-cli-level=DEBUG
```

## 📊 Test Coverage

**Target:** > 80% code coverage

Check coverage:
```bash
pytest tests/ --cov=app --cov-report=term-missing
```

Coverage report:
```bash
pytest tests/ --cov=app --cov-report=html
# Open htmlcov/index.html
```

## 🔄 Continuous Integration

Tests run automatically on:
- Every commit
- Pull requests
- Before merge to develop/main

**GitHub Actions Workflow:**
```yaml
name: Tests
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-python@v4
        with:
          python-version: 3.11
      - run: pip install -r requirements.txt
      - run: pytest tests/ --cov=app
```

## ✅ Test Checklist

When adding new features:

- [ ] Write unit tests for services
- [ ] Write API endpoint tests
- [ ] Write integration tests
- [ ] Test error cases
- [ ] Add fixtures if needed
- [ ] Update this README
- [ ] Ensure > 80% coverage
- [ ] All tests pass locally
- [ ] Tests pass in CI/CD

## 🎯 Best Practices

✅ **Do:**
- Test both happy path and error cases
- Use descriptive test names
- Keep tests focused and small
- Mock external dependencies
- Use fixtures for reusable data
- Test one thing per test
- Use parametrization for similar tests
- Keep tests isolated (no dependencies between tests)

❌ **Don't:**
- Test implementation details
- Create complex test logic
- Skip error cases
- Use global state in tests
- Make external API calls in tests
- Ignore test failures
- Write tests that are harder than code

## 🐛 Debugging Tests

### Run with Breakpoints
```bash
pytest tests/test_api/test_face_endpoints.py -v -s
# -s: Show print statements
```

### Debug with pdb
```python
def test_something():
    import pdb; pdb.set_trace()  # Breakpoint
    result = my_function()
```

### Run Specific Test in Debug Mode
```bash
pytest tests/test_file.py::test_function --pdb
```

## 📚 Test Templates

### New Service Test Template
```python
import pytest
from services.my_service import MyService

class TestMyService:
    """Test MyService"""
    
    @pytest.fixture
    async def my_service(self):
        service = MyService()
        yield service
        await service.close()
    
    @pytest.mark.asyncio
    async def test_feature(self, my_service):
        """Test feature"""
        result = await my_service.feature()
        assert result is not None
```

### New API Endpoint Test Template
```python
import pytest

class TestMyEndpoint:
    """Test /api/v1/my-endpoint"""
    
    def test_get_success(self, client):
        """Test successful GET"""
        response = client.get("/api/v1/my-endpoint")
        assert response.status_code == 200
    
    def test_get_not_found(self, client):
        """Test GET not found"""
        response = client.get("/api/v1/my-endpoint/invalid")
        assert response.status_code == 404
```

## 🔗 Related Documentation

- [Services Layer](../services/README.md)
- [API Routes](../api/README.md)
- [Models](../models/README.md)

---

**Last Updated:** 2025-11-12
