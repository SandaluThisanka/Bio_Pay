"""
Basic tests for biometric service
"""
import pytest
from app.services.liveness_detector import LivenessDetector
from app.services.face_service import FaceRecognitionService
from app.utils.image_utils import base64_to_image, image_to_base64
import numpy as np
import cv2


class TestLivenessDetector:
    """Test liveness detection functionality"""
    
    def test_liveness_detector_initialization(self):
        """Test that liveness detector initializes correctly"""
        detector = LivenessDetector()
        assert detector is not None
        assert detector.min_sharpness == 50.0
    
    def test_detect_with_sample_image(self):
        """Test liveness detection with a sample image"""
        # Create a sample image
        image = np.random.randint(0, 255, (480, 640, 3), dtype=np.uint8)
        
        detector = LivenessDetector()
        result = detector.detect(image)
        
        assert 'is_live' in result
        assert 'confidence' in result
        assert 'checks' in result
        assert isinstance(result['is_live'], bool)
        assert 0.0 <= result['confidence'] <= 1.0


class TestFaceService:
    """Test face recognition service"""
    
    def test_face_service_initialization(self):
        """Test that face service initializes correctly"""
        service = FaceRecognitionService()
        assert service is not None
        assert service.tolerance == 0.6
    
    def test_image_quality_check(self):
        """Test image quality validation"""
        service = FaceRecognitionService()
        
        # Create a test image
        image = np.random.randint(0, 255, (300, 300, 3), dtype=np.uint8)
        
        result = service._check_image_quality(image)
        
        assert 'valid' in result
        assert 'score' in result
        assert isinstance(result['valid'], bool)


class TestImageUtils:
    """Test image utility functions"""
    
    def test_image_to_base64_and_back(self):
        """Test converting image to base64 and back"""
        # Create a test image
        original = np.random.randint(0, 255, (100, 100, 3), dtype=np.uint8)
        
        # Convert to base64
        base64_str = image_to_base64(original)
        assert base64_str is not None
        assert base64_str.startswith('data:image/')
        
        # Convert back to image
        decoded = base64_to_image(base64_str)
        assert decoded is not None
        assert decoded.shape == original.shape


@pytest.mark.asyncio
async def test_health_endpoint():
    """Test basic health endpoint (integration test)"""
    from app.main import app
    from fastapi.testclient import TestClient
    
    client = TestClient(app)
    response = client.get("/health")
    
    assert response.status_code == 200
    data = response.json()
    assert "status" in data
    assert "service" in data


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
