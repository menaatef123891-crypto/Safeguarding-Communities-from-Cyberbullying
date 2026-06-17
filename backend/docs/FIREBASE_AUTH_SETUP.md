# Firebase Auth Setup Guide

## 🔐 Overview

This guide walks through setting up Firebase Authentication for the cyberbullying detection chat system. The backend uses Firebase Admin SDK to manage users and roles, while the Flutter client uses Firebase SDK for client-side authentication.

---

## 📋 Prerequisites

- Firebase project created at [console.firebase.google.com](https://console.firebase.google.com)
- Firebase Admin SDK initialized on backend (via `GOOGLE_APPLICATION_CREDENTIALS`)
- Flutter app with Firebase dependencies

---

## 🛠️ Backend Setup (Already Done)

### Installed Packages
```
firebase-admin
```

### Key Backend Files
- `firebase_client.py` — Firestore initialization
- `firebase_auth.py` — User signup, role management
- `auth.py` — JWT/token verification middleware
- `main.py` — Auth endpoints

### Backend Auth Endpoints

#### 1. **POST /auth/signup** — Register new user
```json
{
  "email": "student@example.com",
  "password": "SecurePassword123!",
  "name": "John Student"
}
```
**Response:**
```json
{
  "uid": "user123abc",
  "email": "student@example.com",
  "name": "John Student",
  "idToken": "<custom-token>"
}
```
- Creates Firebase Auth user
- Creates Firestore profile with role: `student`
- Returns custom token (for testing) or null (use client-side sign-in)

#### 2. **POST /auth/login** — Login (client-side)
```json
{
  "email": "student@example.com",
  "password": "SecurePassword123!"
}
```
**Response:**
```json
{
  "message": "Use Firebase Auth on Flutter client. Send ID token in Authorization: Bearer <token> header."
}
```
- Actual login happens on **Flutter client**, not backend
- Backend validates ID tokens received from client

#### 3. **POST /auth/set-admin** — Grant admin role (admin only)
```json
{
  "user_id": "user123abc",
  "is_admin": true
}
```
**Response:**
```json
{
  "uid": "user123abc",
  "role": "admin",
  "admin": true
}
```
- Only existing admins can grant/revoke admin status
- Updates Firebase custom claims and Firestore profile

---

## 📱 Flutter Client Setup

### 1. Add Firebase Dependencies

```yaml
# pubspec.yaml
dependencies:
  firebase_core: ^26.0.0
  firebase_auth: ^4.0.0
  http: ^1.1.0
```

### 2. Initialize Firebase

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

### 3. Signup Example

```dart
import 'package:firebase_auth/firebase_auth.dart';

final FirebaseAuth _auth = FirebaseAuth.instance;

Future<void> signup(String email, String password, String name) async {
  try {
    // 1. Create Firebase Auth user
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    // 2. Update display name
    await userCredential.user?.updateDisplayName(name);
    
    // 3. Register with backend (optional, for audit)
    final response = await http.post(
      Uri.parse('http://your-backend.com/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'name': name,
      }),
    );
    
    if (response.statusCode == 200) {
      print('User registered successfully');
    }
  } catch (e) {
    print('Signup error: $e');
  }
}
```

### 4. Login Example

```dart
Future<String?> login(String email, String password) async {
  try {
    // 1. Sign in with Firebase
    UserCredential userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    // 2. Get ID token
    String? idToken = await userCredential.user?.getIdToken();
    
    return idToken;
  } catch (e) {
    print('Login error: $e');
    return null;
  }
}
```

### 5. Use ID Token in API Calls

```dart
Future<void> fetchChatRooms(String idToken) async {
  final response = await http.get(
    Uri.parse('http://your-backend.com/chatrooms'),
    headers: {
      'Authorization': 'Bearer $idToken',
      'Content-Type': 'application/json',
    },
  );
  
  if (response.statusCode == 200) {
    print('Rooms: ${response.body}');
  } else if (response.statusCode == 401) {
    print('Token expired, re-authenticate');
  }
}
```

### 6. Listen to Auth State Changes

```dart
StreamBuilder<User?>(
  stream: _auth.authStateChanges(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    if (snapshot.hasData) {
      // User is logged in
      return const ChatScreen();
    } else {
      // User is logged out
      return const LoginScreen();
    }
  },
)
```

---

## 🔑 Setting Admin Roles

### Option 1: Firebase Console UI
1. Go to **Firebase Console** > **Authentication** > **Users**
2. Click on user
3. Add custom claim: `{"admin": true}`

### Option 2: Backend Admin API

```bash
curl -X POST http://192.168.1.16:8000/auth/set-admin \
  -H "Authorization: Bearer <admin-token>" \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "userUid",
    "is_admin": true
  }'
```

### Option 3: Firebase Admin SDK Script

```python
import firebase_admin
from firebase_admin import credentials, auth

# Initialize
cred = credentials.Certificate('path/to/serviceAccount.json')
firebase_admin.initialize_app(cred)

# Make user admin
firebase_auth.set_custom_user_claims('userId', {'admin': True})
print('User is now admin')
```

---

## 🔓 Token Flow

### 1. User Signs Up (Flutter Client)
```
Flutter: POST /auth/signup
  ↓
Backend: Create Firebase Auth user
  ↓
Backend: Create Firestore profile
  ↓
Response: UID + token info
```

### 2. User Logs In (Firebase Client)
```
Flutter: FirebaseAuth.signInWithEmailAndPassword()
  ↓
Firebase: Validates credentials
  ↓
Flutter: Calls await user.getIdToken()
  ↓
Response: ID token (valid for ~1 hour)
```

### 3. User Makes API Call (Flutter Client)
```
Flutter: Set header: Authorization: Bearer <idToken>
  ↓
Backend: Middleware verifies token signature
  ↓
Backend: Extract uid, email, role, admin
  ↓
Backend: Return protected data
```

### 4. Token Expires (Automatic)
```
Firebase SDK: Detects expiration
  ↓
Firebase SDK: Auto-refreshes token
  ↓
Flutter: New token ready, retry request
```

---

## 🛡️ Backend Token Verification

All protected endpoints use this middleware:

```python
# From auth.py

async def verify_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    token = credentials.credentials
    try:
        decoded = firebase_auth.verify_id_token(token)
    except Exception:
        raise HTTPException(status_code=401, detail="Invalid token")
    return decoded

async def get_current_user(token_data: dict = Depends(verify_token)):
    uid = token_data.get("uid")
    email = token_data.get("email")
    role = token_data.get("role") or ("admin" if token_data.get("admin") else "student")
    
    return ensure_user_profile(uid=uid, email=email, role=role)

async def require_admin(user: dict = Depends(get_current_user)):
    if user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Admin access required")
    return user
```

---

## 🚀 Quick Start

### Backend
```bash
cd backend
pip install -r requirements.txt
export GOOGLE_APPLICATION_CREDENTIALS=/path/to/serviceAccount.json
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

### Flutter Client
1. Run `flutterfire configure` in Flutter project
2. Copy generated `firebase_options.dart`
3. Initialize Firebase in `main.dart`
4. Use examples above for signup/login/API calls

---

## 🐛 Troubleshooting

| Issue | Cause | Solution |
|-------|-------|----------|
| `GOOGLE_APPLICATION_CREDENTIALS not set` | Missing env var | Set to Firebase service account JSON path |
| `Invalid Firebase ID token` | Expired or wrong token | Ensure Flutter app is calling `getIdToken()` after login |
| `401 Unauthorized` | Token not in header | Add `Authorization: Bearer <token>` header |
| `403 Forbidden` | Not admin | Grant admin role via console or API |
| `User already exists` | Email registered | Catch exception and show "Please login instead" |

---

## 📚 References

- [Firebase Admin SDK (Python)](https://firebase.google.com/docs/database/admin/start)
- [Firebase Auth (Flutter)](https://firebase.flutter.dev/docs/auth/overview)
- [Firebase Custom Claims](https://firebase.google.com/docs/auth/admin-sdk-setup#service-accounts)
- [ID Token Verification](https://firebase.google.com/docs/auth/admin-sdk-setup#verify-id-tokens)
