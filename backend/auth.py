from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from firebase_admin import auth as firebase_auth
from services.firestore_service import ensure_user_profile

# ده المسؤول عن إظهار زرار الـ Authorize وعلامة القفل في الـ Swagger
security = HTTPBearer()

async def verify_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    # لو التوكن مش مبعوت، الـ HTTPBearer هيرفض تلقائي ويرجع 401
    token = credentials.credentials
    try:
        # فك تشفير التوكن والتأكد منه عبر سيرفرات Firebase
        decoded = firebase_auth.verify_id_token(token)
        return decoded
    except Exception as e:
        error_detail = str(e)
        print(f"Token verification error: {error_detail}")  # طباعة الأيرور في الـ Terminal
        # رجعنا الأيرور الحقيقي هنا عشان يظهرلك في الـ Response بتاع الـ Swagger
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"Firebase Auth Error: {error_detail}",
            headers={"WWW-Authenticate": "Bearer"},
        )

async def get_current_user(token_data: dict = Depends(verify_token)):
    uid = token_data.get("uid")
    email = token_data.get("email")
    name = token_data.get("name") or token_data.get("displayName") or "طالب"
    role = token_data.get("role") or ("admin" if token_data.get("admin") else "student")

    if not uid or not email:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED, 
            detail="Authenticated token is missing user identity"
        )

    # تشغيل سيرفيس الفايرستور عشان نضمن إن الطالب له بروفايل في الداتابيز
    return ensure_user_profile(uid=uid, email=email, name=name, role=role)

async def require_admin(user: dict = Depends(get_current_user)):
    if user.get("role") != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN, 
            detail="Admin access required"
        )
    return user