# Arabic Cyberbullying Detection System

An AI-powered graduation project developed at the Egyptian E-Learning University (EELU) to detect, prevent, and manage cyberbullying in Arabic school chat applications in real time. The system analyzes messages before delivery using Natural Language Processing (NLP) and Machine Learning techniques, automatically blocks harmful content, generates warnings, and notifies school administrators, creating a safer and more respectful digital learning environment.

---

## 🎯 Project Objectives

- Detect cyberbullying in Arabic messages with high accuracy.
- Prevent harmful content from reaching students.
- Enable administrators to monitor and respond to incidents promptly.
- Promote a safe and respectful online communication environment.
- Support schools with intelligent moderation tools.

---

## 📊 Model Performance

| Component | Details |
|-----------|---------|
| Feature Extraction | TF-IDF + AraBERT |
| Classification Models | SVM + CNN + BiLSTM |
| Language | Arabic |
| Final Accuracy | 91.89% |

---

## 📊 Data Model

```mermaid
erDiagram

    User ||--o{ Message : sends
    User ||--o{ Warning : receives

    User {
        string user_id PK
        string name
        string email
        string role "admin/student"
        string status "active/blocked"
        int warning_count
    }

    ChatRoom ||--o{ Message : contains

    ChatRoom {
        string chat_id PK
        string name
        bool is_locked
    }

    Message ||--|| Report : generates
    Message ||--o{ Warning : triggers

    Message {
        string message_id PK
        string content
        datetime timestamp
        string sender_id FK
        string chat_id FK
        bool is_flagged
        float toxicity_score
    }

    Membership {
        string membership_id PK
        string user_id FK
        string chat_id FK
    }

    User ||--o{ Membership : joins
    ChatRoom ||--o{ Membership : has

    Report {
        string report_id PK
        string message_id FK
        datetime detected_at
        string action_taken "warning/deleted/blocked"
    }

    Warning {
        string warning_id PK
        string user_id FK
        string message_id FK
        datetime warning_date
    }
```

---

## 🏗️ Architecture

- **Frontend:** Flutter (Dart)
- **Backend:** FastAPI (Python)
- **AI Service:** FastAPI (Python)
- **Database:** Firebase Firestore
- **Authentication:** Firebase Authentication
- **AI & NLP:** TF-IDF, AraBERT, SVM, CNN, BiLSTM

---

## 🚀 Features

- Real-time Arabic cyberbullying detection.
- Automatic blocking of harmful messages before delivery.
- Toxicity score calculation and message classification.
- Instant notifications for school administrators.
- Automatic warning generation for offenders.
- User moderation and account blocking.
- Admin dashboard for monitoring incidents and reports.
- Secure chat platform for students.
- Cross-platform mobile application developed with Flutter.
- Tracking harmful behavior and warning history.

---

## 🔄 System Workflow

1. Student sends a message.
2. Message is analyzed by the AI detection service.
3. NLP preprocessing and feature extraction are applied.
4. The hybrid model predicts whether the message contains cyberbullying.
5. Safe messages are delivered normally.
6. Harmful messages are blocked automatically.
7. A warning is issued to the sender.
8. The incident is stored in Firebase Firestore.
9. Administrators receive an instant notification.

---

## 🛠️ Setup Instructions

### Backend

```bash
cd backend

pip install -r requirements.txt

uvicorn main:app --host 0.0.0.0 --port 8000
```

---

### AI Service

```bash
cd AI Models

pip install -r requirements.txt

uvicorn api_vs:app --host 0.0.0.0 --port 8001
```

---

### Flutter App

```bash
flutter pub get

flutter run
```

---

Make sure the Backend and AI Service are running before starting the Flutter application.

---

## 🔑 Test Accounts

**Account 1**

Email: sandy@gmail.com  
Password: sandy12345  

**Account 2**

Email: roma@gmail.com  
Password: roma12345  

**Account 3**

Email: josten@gmail.com  
Password: josten12345  

**Account 4**

Email: kermena@gmail.com  
Password: kermena12345  

---

## 👨‍🏫 Supervision

**Supervisor:** Dr. Yasmine Mahmoud

**Teaching Assistant:** Eng. Engy Emad

---

## 👩‍💻 Team

Graduation Project Team

**Egyptian E-Learning University (EELU)**

Faculty of Computers and Information Technology

Class of 2026
