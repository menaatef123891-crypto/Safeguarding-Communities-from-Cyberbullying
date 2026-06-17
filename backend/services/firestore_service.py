from datetime import datetime
from uuid import uuid4
from fastapi import HTTPException
from firebase_admin import firestore as fa_firestore

# استيراد أداة الفلترة الحديثة لمنع الخطأ 500
from google.cloud.firestore_v1.base_query import FieldFilter
from firebase_client import get_firestore

db = get_firestore()

# =========================
# USERS
# =========================

def get_user(uid: str):
    if not uid:  # 🔥 حماية من uid فاضي
        return None

    doc = db.collection("users").document(uid).get()
    return doc.to_dict() if doc.exists else None


def ensure_user_profile(
    uid: str,
    email: str,
    name: str = None,
    role: str = "student",
):
    user_ref = db.collection("users").document(uid)
    user_doc = user_ref.get()

    if not user_doc.exists:
        payload = {
            "uid": uid,
            "email": email,
            "name": name,
            "role": role,
            "status": "active",
            "warning_count": 0,
            "created_at": datetime.utcnow(),
        }
        user_ref.set(payload)
        return payload

    existing = user_doc.to_dict()

    if name and existing.get("name") != name:
        user_ref.update({"name": name})
        existing["name"] = name

    if existing.get("role") != role:
        user_ref.update({"role": role})
        existing["role"] = role

    return existing


# =========================
# CHAT ROOMS
# =========================

def create_chatroom(name: str):
    chat_ref = db.collection("chatrooms").document()

    payload = {
        "chat_id": chat_ref.id,
        "name": name,
        "is_locked": False,
        "created_at": datetime.utcnow(),
    }

    chat_ref.set(payload)
    return payload


def list_chatrooms():
    docs = db.collection("chatrooms").stream()
    return [{"id": doc.id, **doc.to_dict()} for doc in docs]


def get_chatroom(chat_id: str):
    room_doc = db.collection("chatrooms").document(chat_id).get()

    if not room_doc.exists:
        raise HTTPException(status_code=404, detail="Chat room not found")

    return room_doc.to_dict()


def join_chatroom(chat_id: str, uid: str):
    get_chatroom(chat_id)

    membership_ref = db.collection("memberships").document(f"{chat_id}_{uid}")

    payload = {
        "membership_id": f"{chat_id}_{uid}",
        "user_id": uid,
        "chat_id": chat_id,
        "joined_at": datetime.utcnow(),
    }

    membership_ref.set(payload)
    return payload


def user_in_chat(chat_id: str, uid: str):
    if not uid:
        return False

    member_doc = db.collection("memberships").document(f"{chat_id}_{uid}").get()
    return member_doc.exists


# =========================
# MESSAGES
# =========================

def create_message(
    chat_id: str,
    uid: str,
    content: str,
    is_flagged: bool,
    toxicity_score: float,
):
    chat = get_chatroom(chat_id)

    if chat.get("is_locked"):
        raise HTTPException(status_code=403, detail="Chat room is locked")

    if not uid:
        raise HTTPException(status_code=400, detail="Invalid user id")

    user = get_user(uid)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    if user.get("status") == "blocked":
        raise HTTPException(status_code=403, detail="User is blocked")

    if not user_in_chat(chat_id, uid):
        raise HTTPException(status_code=403, detail="User must join chat room first")

    message_ref = db.collection("messages").document()

    payload = {
        "message_id": message_ref.id,
        "chat_id": chat_id,
        "sender_id": uid,
        "sender_name": user.get("name", "طالب"),
        "content": content,
        "timestamp": datetime.utcnow(),
        "is_flagged": is_flagged,
        "toxicity_score": float(toxicity_score),
    }

    message_ref.set(payload)

    return payload


def list_messages(chat_id: str):
    get_chatroom(chat_id)

    # تم إصلاح طريقة الفلترة هنا لتطابق المعايير الجديدة المانعة للانهيار
    query = (
        db.collection("messages")
        .where(filter=FieldFilter("chat_id", "==", chat_id))
        .order_by("timestamp")
    )

    messages = []

    for doc in query.stream():
        msg = doc.to_dict()

        sender_id = msg.get("sender_id")

        # 1️⃣ الأول: من الرسالة نفسها
        name = msg.get("sender_name")

        # 2️⃣ لو فاضي: من users
        if not name:
            user = get_user(sender_id)
            if user:
                name = user.get("name")

        # 3️⃣ fallback نهائي
        msg["sender_name"] = name or "طالب"

        messages.append({"id": doc.id, **msg})

    return messages


def get_message(message_id: str):
    if not message_id:
        raise HTTPException(status_code=400, detail="Invalid message id")

    doc = db.collection("messages").document(message_id).get()

    if not doc.exists:
        raise HTTPException(status_code=404, detail="Message not found")

    return doc.to_dict()


# =========================
# REPORTS
# =========================

def create_report(message_id: str, action_taken: str, note: str = None):
    report_id = str(uuid4())

    payload = {
        "report_id": report_id,
        "message_id": message_id,
        "detected_at": datetime.utcnow(),
        "action_taken": action_taken,
        "note": note,
    }

    db.collection("reports").document(report_id).set(payload)

    if message_id != "blocked_message":
        msg_ref = db.collection("messages").document(message_id)

        if msg_ref.get().exists:
            if action_taken in {"deleted", "blocked"}:
                msg_ref.update({"is_flagged": True})

    return payload


# =========================
# WARNINGS
# =========================

def create_warning(user_id: str, message_id: str):
    get_message(message_id)

    warning_id = str(uuid4())

    payload = {
        "warning_id": warning_id,
        "user_id": user_id,
        "message_id": message_id,
        "warning_date": datetime.utcnow(),
    }

    db.collection("warnings").document(warning_id).set(payload)

    db.collection("users").document(user_id).update({
        "warning_count": fa_firestore.Increment(1)
    })

    return payload


# =========================
# ADMIN ACTIONS
# =========================

def block_user(user_id: str):
    if not user_id:
        raise HTTPException(status_code=400, detail="Invalid user id")

    user_ref = db.collection("users").document(user_id)

    if not user_ref.get().exists:
        raise HTTPException(status_code=404, detail="User not found")

    user_ref.update({"status": "blocked"})
    return user_ref.get().to_dict()


def lock_chatroom(chat_id: str, locked: bool = True):
    chat_ref = db.collection("chatrooms").document(chat_id)

    if not chat_ref.get().exists:
        raise HTTPException(status_code=404, detail="Chat room not found")

    chat_ref.update({"is_locked": locked})
    return chat_ref.get().to_dict()