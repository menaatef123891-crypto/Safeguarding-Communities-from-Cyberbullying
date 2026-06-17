# Cyberbullying Detection Chat System - ERD

## 📌 Overview

This ERD represents a mobile chat application designed to detect cyberbullying and protect students through monitoring, warnings, and admin control.

---

## 🟢 Entities

### 1. User

* user_id (PK)
* name
* email
* role (admin / student)
* status (active / blocked)
* warning_count

---

### 2. ChatRoom

* chat_id (PK)
* name
* is_locked

---

### 3. Message

* message_id (PK)
* content
* timestamp
* sender_id (FK → User)
* chat_id (FK → ChatRoom)
* is_flagged
* toxicity_score

---

### 4. Membership

* membership_id (PK)
* user_id (FK → User)
* chat_id (FK → ChatRoom)

---

### 5. Report

* report_id (PK)
* message_id (FK → Message)
* detected_at
* action_taken (warning / deleted / blocked)

---

### 6. Warning

* warning_id (PK)
* user_id (FK → User)
* message_id (FK → Message)
* warning_date

---

## 🔗 Relationships

* A User can send many Messages (1 : Many)
* A ChatRoom contains many Messages (1 : Many)
* Users can join multiple ChatRooms and each ChatRoom can have multiple Users (Many : Many via Membership)
* A Message can generate a Report (1 : 1)
* A User can receive multiple Warnings (1 : Many)
* A Message can trigger a Warning

---

## 🧠 ERD Diagram (Text Representation)

```
User ─────< Message >───── ChatRoom
  │                          │
  │                          │
  └────< Warning >──── Message
  │
  └────< Membership >──── ChatRoom

Message ─────< Report
```

---

## 🎯 Key Features

* Real-time chat between students
* Admin control over users and chat rooms
* AI-based cyberbullying detection
* Automatic warning system
* User blocking and moderation
* Tracking harmful behavior

---

## 💡 Notes

* `toxicity_score` is generated using AI/NLP models
* `is_flagged` indicates harmful messages
* `warning_count` helps track repeated offenses
* Admin can lock chat rooms and manage users
