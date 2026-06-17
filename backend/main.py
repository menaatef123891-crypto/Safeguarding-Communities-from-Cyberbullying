from fastapi import FastAPI, Depends, Request, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from typing import List
import requests
from datetime import datetime
import traceback

# استيراد أداة الفلترة الحديثة لحل مشكلة الخطأ 500
from google.cloud.firestore_v1.base_query import FieldFilter

import firebase_client

from auth import get_current_user, require_admin, security

from firebase_auth import (
    login_user,
    signup_user,
    SignupRequest,
    LoginRequest,
    SignupResponse,
    LoginResponse,
)

from schemas import (
    ChatRoomCreate,
    ChatRoomResponse,
    MessageCreate,
    MessageResponse,
    ReportCreate,
    UserProfile,
)

from services.firestore_service import (
    block_user,
    create_chatroom,
    create_message,
    create_report,
    create_warning,
    get_message,
    join_chatroom,
    list_chatrooms,
    list_messages,
    lock_chatroom,
)

app = FastAPI()

# ==========================================
# 🚨 GLOBAL EXCEPTION HANDLER (مصيدة الأخطاء)
# ==========================================
@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    print("🚨🚨🚨 GLOBAL ERROR CAUGHT 🚨🚨🚨")
    traceback.print_exc()
    return JSONResponse(
        status_code=500,
        content={"detail": f"Internal Server Error: {str(exc)}"}
    )

# =========================
# CORS
# =========================

app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://localhost:\d+|http://127\.0\.0\.1:\d+",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# =========================
# HEALTH CHECK
# =========================

@app.get("/")
def home():
    return {"message": "Firebase backend is working 🚀"}

# =========================
# AUTH
# =========================

@app.post("/auth/signup", response_model=SignupResponse)
async def signup(data: SignupRequest):
    return signup_user(data.email, data.password, data.name)


@app.post("/auth/login", response_model=LoginResponse)
async def login(data: LoginRequest):
    return login_user(data.email, data.password)


@app.get("/users/me", response_model=UserProfile, dependencies=[Depends(security)])
def get_profile(user: dict = Depends(get_current_user)):
    return user


# =========================
# CHATROOMS
# =========================

@app.get("/chatrooms", response_model=List[ChatRoomResponse], dependencies=[Depends(security)])
def get_rooms():
    rooms = list_chatrooms()
    return [ChatRoomResponse(**doc) for doc in rooms]


@app.post("/chatrooms", dependencies=[Depends(security)])
def create_room(payload: ChatRoomCreate, user: dict = Depends(get_current_user)):
    return create_chatroom(title=payload.title, created_by=user["uid"])


@app.post("/chatrooms/{chat_id}/join", dependencies=[Depends(security)])
def join_room(chat_id: str, user: dict = Depends(get_current_user)):
    return join_chatroom(chat_id=chat_id, uid=user["uid"])


# =========================
# MESSAGES + AI MODERATION
# =========================

@app.post("/chatrooms/{chat_id}/messages", dependencies=[Depends(security)])
def send_message(chat_id: str, payload: MessageCreate, user: dict = Depends(get_current_user)):

    join_chatroom(chat_id=chat_id, uid=user["uid"])

    # =========================
    # CALL AI SERVER (LOCALHOST)
    # =========================
    try:
        ai_response = requests.post(
            "http://127.0.0.1:8001/predict",  # الربط الداخلي المستقر والآمن للـ AI
            json={
                "text": payload.content,
                "user_id": user["uid"],
                "user_name": user.get("name", "طالب"),
            },
            timeout=10,
        )
        ai_result = ai_response.json()

    except Exception as e:
        print("❌ AI SERVER CONNECTION FAILED:", str(e))
        raise HTTPException(status_code=500, detail=f"AI server error: {str(e)}")

    prediction = ai_result.get("prediction", ai_result.get("label", ""))
    toxicity_score = ai_result.get("confidence", ai_result.get("score", 0.0))

    # =========================
    # FIXED FLAG LOGIC 🔥
    # =========================
    is_flagged = str(prediction).strip().lower() == "cyberbullying"
    print("📊 AI RESULT FROM SERVER:", ai_result)

    # =========================
    # IF CYBERBULLYING
    # =========================
    if is_flagged:
        print("🚨 ENTERED FLAGGED BLOCK - SAVING TO NOTIFICATIONS")
        class_name = "غير محدد"
        try:
            chat_docs = (
                firebase_client.db.collection("chatrooms")
                .where(filter=FieldFilter("chat_id", "==", chat_id))
                .limit(1)
                .stream()
            )
            for doc in chat_docs:
                class_name = doc.to_dict().get("name", "غير محدد")
                break
        except Exception as e:
            print("Error loading class name:", e)

        firebase_client.db.collection("notifications").add({
            "type": "cyberbullying",
            "user_id": user["uid"],
            "user_name": user.get("name", "طالب"),
            "className": class_name,
            "chat_id": chat_id,
            "content": payload.content,
            "confidence": toxicity_score,
            "prediction": prediction,
            "status": "pending",
            "severity": "high" if toxicity_score > 0.8 else "medium",
            "time": datetime.utcnow()
        })

        return {
            "status": "blocked",
            "message": "Message blocked due to cyberbullying",
            "ai_result": ai_result,
        }

    # =========================
    # NORMAL MESSAGE
    # =========================
    message = create_message(
        chat_id=chat_id,
        uid=user["uid"],
        content=payload.content,
        is_flagged=False,
        toxicity_score=toxicity_score,
    )

    # تصحيح الـ Mapping هنا ليتطابق مع الـ Firestore Service المكتوبة عندك
    return {
        "status": "sent",
        "data": {
            "id": message.get("message_id", message.get("id", "msg_id")),
            "chat_id": chat_id,
            "sender_id": user["uid"],
            "sender_name": message.get("sender_name", user.get("name", "طالب")),
            "content": payload.content,
            "is_flagged": False,
            "toxicity_score": toxicity_score,
            "created_at": str(message.get("timestamp", message.get("created_at", datetime.utcnow()))),
        }
    }


# =========================
# GET MESSAGES
# =========================

@app.get("/chatrooms/{chat_id}/messages", response_model=List[MessageResponse], dependencies=[Depends(security)])
def get_messages(chat_id: str, user: dict = Depends(get_current_user)):

    join_chatroom(chat_id=chat_id, uid=user["uid"])
    messages_list = list_messages(chat_id=chat_id)

    result = []
    for msg in messages_list:
        msg["sender_name"] = msg.get("sender_name", "طالب")
        result.append(MessageResponse(**msg))

    return result


# =========================
# REPORTS / ADMIN
# =========================

@app.post("/messages/{message_id}/report", dependencies=[Depends(security)])
def report_message(message_id: str, payload: ReportCreate, admin: dict = Depends(require_admin)):

    report = create_report(
        message_id=message_id,
        action_taken=payload.action_taken,
        note=payload.note,
    )

    if payload.action_taken == "warning":
        message = get_message(message_id)
        create_warning(
            user_id=message["sender_id"],
            message_id=message_id,
        )

    return report


@app.patch("/chatrooms/{chat_id}/lock", dependencies=[Depends(security)])
def lock_room(chat_id: str, admin: dict = Depends(require_admin)):
    return lock_chatroom(chat_id=chat_id, locked=True)


@app.patch("/users/{user_id}/block", dependencies=[Depends(security)])
def block_user_route(user_id: str, admin: dict = Depends(require_admin)):
    return block_user(user_id=user_id)