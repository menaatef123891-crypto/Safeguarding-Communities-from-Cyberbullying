import json
import os
import requests
from pydantic import BaseModel
from firebase_admin import auth as firebase_auth
from fastapi import HTTPException
from services.firestore_service import ensure_user_profile


# =========================
# 📦 Request Models
# =========================

class SignupRequest(BaseModel):
    email: str
    password: str
    name: str


class LoginRequest(BaseModel):
    email: str
    password: str


# =========================
# 📤 Response Models
# =========================

class SignupResponse(BaseModel):
    uid: str
    email: str
    name: str
    idToken: str


class LoginResponse(BaseModel):
    uid: str
    email: str
    name: str
    idToken: str
    refreshToken: str
    expiresIn: str


class SetAdminRequest(BaseModel):
    user_id: str
    is_admin: bool


# =========================
# 🔑 Load Firebase API Key
# =========================
def load_firebase_api_key():
    """
    Load Firebase API Key from environment or google-services.json
    """
    api_key = os.getenv("FIREBASE_API_KEY")

    if api_key:
        return api_key

    config_path = os.path.join(os.path.dirname(__file__), "google-services.json")

    if os.path.exists(config_path):
        with open(config_path, "r", encoding="utf-8") as fh:
            config = json.load(fh)

        for client in config.get("client", []):
            for api in client.get("api_key", []):
                if api.get("current_key"):
                    return api.get("current_key")

    raise RuntimeError("Firebase API key not configured")


# =========================
# 🟢 SIGNUP USER
# =========================
def signup_user(email: str, password: str, name: str):
    """
    Create user in Firebase Auth + Firestore profile
    """

    try:
        user = firebase_auth.create_user(
            email=email,
            password=password,
            display_name=name
        )

    except Exception as e:
        error_msg = str(e)

        # 🔴 Handle common Firebase errors
        if "EMAIL_EXISTS" in error_msg:
            raise HTTPException(status_code=400, detail="Email already exists")

        if "WEAK_PASSWORD" in error_msg:
            raise HTTPException(status_code=400, detail="Weak password")

        raise HTTPException(status_code=400, detail=error_msg)

    # 🧠 Create Firestore profile (ONLY ON SIGNUP)
    try:
        ensure_user_profile(
            uid=user.uid,
            email=email,
            name=name,
            role="student"
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Firestore error: {str(e)}")

    # 🔐 Auto login after signup
    login_result = login_user(email=email, password=password)

    return {
        "uid": user.uid,
        "email": user.email,
        "name": name,
        "idToken": login_result.get("idToken"),
    }


# =========================
# 🔐 LOGIN USER
# =========================
def login_user(email: str, password: str):
    """
    Login using Firebase REST API
    """

    api_key = load_firebase_api_key()

    endpoint = (
        f"https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key={api_key}"
    )

    payload = {
        "email": email,
        "password": password,
        "returnSecureToken": True,
    }

    response = requests.post(endpoint, json=payload)
    data = response.json()

    if response.status_code != 200:
        message = data.get("error", {}).get("message", "Login failed")
        raise HTTPException(status_code=400, detail=message)

    uid = data.get("localId")

    if not uid:
        raise HTTPException(status_code=400, detail="Missing UID in response")

    # ⚠️ IMPORTANT FIX:
    # ❌ كان بيعمل Firestore read كل login → سبب Quota exceeded
    # ✅ دلوقتي معطّل عشان يمنع crash
    #
    # ensure_user_profile(uid=uid, email=email, name=data.get("displayName"), role="student")

    return {
        "uid": uid,
        "email": email,
        "name": data.get("displayName") or "",
        "idToken": data.get("idToken"),
        "refreshToken": data.get("refreshToken"),
        "expiresIn": data.get("expiresIn"),
    }


# =========================
# 👑 SET ADMIN ROLE
# =========================
def set_admin_role(user_id: str, is_admin: bool):
    """
    Assign admin role using Firebase custom claims
    """

    try:
        firebase_auth.set_custom_user_claims(user_id, {"admin": is_admin})

    except firebase_auth.UserNotFoundError:
        raise HTTPException(status_code=404, detail="User not found")

    return {"uid": user_id, "admin": is_admin}


# =========================
# 👤 GET OR CREATE USER
# =========================
def get_or_create_user_on_login(email: str):
    """
    Only use if needed — avoid heavy Firestore calls in login flow
    """

    try:
        user = firebase_auth.get_user_by_email(email)
    except firebase_auth.UserNotFoundError:
        raise HTTPException(status_code=401, detail="User not found")

    # ⚠️ ممكن تعمل quota issue لو اتستخدمت كتير
    ensure_user_profile(
        uid=user.uid,
        email=user.email,
        name=user.display_name,
        role="student"
    )

    return user.uid