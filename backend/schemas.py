from datetime import datetime
from typing import Optional, Any
from pydantic import BaseModel

class ChatRoomCreate(BaseModel):
    name: str

class ChatRoomResponse(BaseModel):
    id: str
    name: str
    is_locked: bool

class MessageCreate(BaseModel):
    content: str

class MessageResponse(BaseModel):
    id: str
    content: str
    sender_id: str
    sender_name: Optional[str] = None
    chat_id: str
    timestamp: datetime
    is_flagged: Optional[bool] = False
    toxicity_score: Optional[float] = 0.0

class ReportCreate(BaseModel):
    action_taken: str
    note: Optional[str] = None

class UserProfile(BaseModel):
    uid: str
    email: str
    name: Optional[str] = None
    role: str
    status: str
    warning_count: int