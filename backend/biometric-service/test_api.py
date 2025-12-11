"""
Sample test script for BioPay Biometric Service
Demonstrates how to use the API
"""
import requests
import base64
import json
from pathlib import Path


BASE_URL = "http://localhost:8001"


def encode_image_to_base64(image_path: str) -> str:
    """Convert image file to base64 string"""
    with open(image_path, "rb") as image_file:
        encoded = base64.b64encode(image_file.read()).decode('utf-8')
        return f"data:image/jpeg;base64,{encoded}"


def test_health():
    """Test health endpoint"""
    print("\n" + "="*60)
    print("Testing Health Endpoint")
    print("="*60)
    
    response = requests.get(f"{BASE_URL}/health")
    print(f"Status Code: {response.status_code}")
    print(f"Response: {json.dumps(response.json(), indent=2)}")
    
    return response.status_code == 200


def test_metrics():
    """Test metrics endpoint"""
    print("\n" + "="*60)
    print("Testing Metrics Endpoint")
    print("="*60)
    
    response = requests.get(f"{BASE_URL}/metrics")
    print(f"Status Code: {response.status_code}")
    print(f"Response: {json.dumps(response.json(), indent=2)}")
    
    return response.status_code == 200


def test_enroll_face(user_id: int, image_path: str):
    """Test face enrollment"""
    print("\n" + "="*60)
    print(f"Testing Face Enrollment for User {user_id}")
    print("="*60)
    
    if not Path(image_path).exists():
        print(f"❌ Image file not found: {image_path}")
        print("Please provide a valid image path")
        return None
    
    try:
        image_base64 = encode_image_to_base64(image_path)
        
        payload = {
            "user_id": user_id,
            "image_base64": image_base64
        }
        
        response = requests.post(
            f"{BASE_URL}/biometric/enroll",
            json=payload
        )
        
        print(f"Status Code: {response.status_code}")
        result = response.json()
        print(f"Response: {json.dumps(result, indent=2)}")
        
        if result.get("success"):
            print(f"\n✅ Face enrolled successfully!")
            print(f"   Face ID: {result.get('face_id')}")
            print(f"   Liveness Passed: {result.get('liveness_passed')}")
            print(f"   Liveness Confidence: {result.get('liveness_confidence'):.2%}")
            print(f"   Quality Score: {result.get('quality_score'):.2%}")
            return result.get('face_id')
        else:
            print(f"\n❌ Enrollment failed: {result.get('message')}")
            return None
            
    except Exception as e:
        print(f"❌ Error: {e}")
        return None


def test_verify_face(user_id: int, image_path: str):
    """Test face verification"""
    print("\n" + "="*60)
    print(f"Testing Face Verification for User {user_id}")
    print("="*60)
    
    if not Path(image_path).exists():
        print(f"❌ Image file not found: {image_path}")
        return False
    
    try:
        image_base64 = encode_image_to_base64(image_path)
        
        payload = {
            "user_id": user_id,
            "image_base64": image_base64,
            "require_liveness": True
        }
        
        response = requests.post(
            f"{BASE_URL}/biometric/verify",
            json=payload
        )
        
        print(f"Status Code: {response.status_code}")
        result = response.json()
        print(f"Response: {json.dumps(result, indent=2)}")
        
        if result.get("success"):
            if result.get("verified"):
                print(f"\n✅ Face verified successfully!")
                print(f"   Confidence: {result.get('confidence'):.2%}")
                print(f"   Match Distance: {result.get('match_distance'):.4f}")
                print(f"   Liveness Passed: {result.get('liveness_passed')}")
            else:
                print(f"\n❌ Face verification failed!")
                print(f"   Message: {result.get('message')}")
            return result.get("verified")
        else:
            print(f"\n❌ Verification error: {result.get('message')}")
            return False
            
    except Exception as e:
        print(f"❌ Error: {e}")
        return False


def test_get_user_face(user_id: int):
    """Test getting user face info"""
    print("\n" + "="*60)
    print(f"Testing Get User Face for User {user_id}")
    print("="*60)
    
    response = requests.get(f"{BASE_URL}/biometric/user/{user_id}")
    print(f"Status Code: {response.status_code}")
    
    if response.status_code == 200:
        result = response.json()
        print(f"Response: {json.dumps(result, indent=2)}")
        print(f"\n✅ User face found!")
        return True
    else:
        print(f"❌ User face not found")
        return False


def test_search_face(image_path: str):
    """Test face search"""
    print("\n" + "="*60)
    print("Testing Face Search")
    print("="*60)
    
    if not Path(image_path).exists():
        print(f"❌ Image file not found: {image_path}")
        return []
    
    try:
        image_base64 = encode_image_to_base64(image_path)
        
        payload = {
            "image_base64": image_base64,
            "search_type": "user",
            "top_k": 5,
            "min_confidence": 0.5
        }
        
        response = requests.post(
            f"{BASE_URL}/biometric/search",
            json=payload
        )
        
        print(f"Status Code: {response.status_code}")
        result = response.json()
        print(f"Response: {json.dumps(result, indent=2)}")
        
        if result.get("success"):
            matches = result.get("matches", [])
            print(f"\n✅ Found {len(matches)} matches out of {result.get('total_searched')} faces")
            for i, match in enumerate(matches, 1):
                print(f"   {i}. User {match['user_id']}: {match['confidence']:.2%} confidence")
            return matches
        else:
            print(f"\n❌ Search failed")
            return []
            
    except Exception as e:
        print(f"❌ Error: {e}")
        return []


def test_delete_face(user_id: int):
    """Test face deletion"""
    print("\n" + "="*60)
    print(f"Testing Face Deletion for User {user_id}")
    print("="*60)
    
    payload = {"user_id": user_id}
    
    response = requests.delete(
        f"{BASE_URL}/biometric/delete",
        json=payload
    )
    
    print(f"Status Code: {response.status_code}")
    result = response.json()
    print(f"Response: {json.dumps(result, indent=2)}")
    
    if result.get("success"):
        print(f"\n✅ Face deleted successfully")
        return True
    else:
        print(f"\n❌ Deletion failed")
        return False


def main():
    """Main test runner"""
    print("="*60)
    print("BioPay Biometric Service - Test Suite")
    print("="*60)
    print("\nMake sure the service is running on http://localhost:8001")
    print("You can start it with: python run.py")
    
    input("\nPress Enter to continue...")
    
    # Test basic endpoints
    if not test_health():
        print("\n❌ Service not available. Please start the service first.")
        return
    
    test_metrics()
    
    # For face tests, you need actual images
    print("\n" + "="*60)
    print("Face Recognition Tests")
    print("="*60)
    print("\nNote: The following tests require actual face images.")
    print("Please provide the path to a face image when prompted.")
    
    run_face_tests = input("\nRun face recognition tests? (y/n): ")
    
    if run_face_tests.lower() == 'y':
        image_path = input("Enter path to a face image: ").strip()
        
        if Path(image_path).exists():
            # Test enrollment
            user_id = 9999  # Test user ID
            face_id = test_enroll_face(user_id, image_path)
            
            if face_id:
                # Test verification with same image
                test_verify_face(user_id, image_path)
                
                # Test getting user face
                test_get_user_face(user_id)
                
                # Test search
                test_search_face(image_path)
                
                # Test deletion
                delete = input("\nDelete the test face? (y/n): ")
                if delete.lower() == 'y':
                    test_delete_face(user_id)
        else:
            print(f"❌ Image not found: {image_path}")
    
    print("\n" + "="*60)
    print("✅ Test suite completed!")
    print("="*60)


if __name__ == "__main__":
    main()
