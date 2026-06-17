import requests
import json

# Test the login endpoint
BASE_URL = "http://127.0.0.1:8000"

# Test data - adjust email/password to a real registered user
test_payload = {
    "email": "test@example.com",
    "password": "TestPassword123"
}

print("Testing POST /auth/login")
print(f"Payload: {json.dumps(test_payload, indent=2)}")

try:
    response = requests.post(
        f"{BASE_URL}/auth/login",
        json=test_payload,
        headers={"Content-Type": "application/json"}
    )
    
    print(f"\nStatus Code: {response.status_code}")
    print(f"Response: {json.dumps(response.json(), indent=2)}")
    
    if response.status_code == 200:
        print("\n✓ Login successful!")
        print(f"ID Token: {response.json().get('idToken')}")
    elif response.status_code == 422:
        print("\n✗ Validation error - check request format")
    else:
        print(f"\n✗ Error: {response.status_code}")
        
except Exception as e:
    print(f"\n✗ Request failed: {e}")
