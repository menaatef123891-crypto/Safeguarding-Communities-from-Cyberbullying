# flutter_application_1

A new Flutter project.

## 📊 Database Schema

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

## 🏗️ Architecture

- **Frontend**: Flutter mobile app
- **Backend**: FastAPI with Firebase Authentication
- **Database**: Firebase Firestore
- **AI**: Toxicity detection using NLP models

## 🚀 Features

- Real-time chat between students
- Admin control over users and chat rooms
- AI-based cyberbullying detection
- Automatic warning system
- User blocking and moderation
- Tracking harmful behavior

## 📁 Project Structure

```
flutter_application_1/
├── lib/                    # Flutter frontend
├── backend/               # FastAPI backend
│   ├── services/         # Business logic
│   ├── docs/            # Backend documentation
│   └── main.py          # API endpoints
├── docs/                # Project documentation
└── android/ios/         # Mobile platforms
```

## 🛠️ Setup

### Backend Setup
```bash
cd backend
pip install -r requirements.txt
fastapi dev main.py
```

### Frontend Setup
```bash
flutter pub get
flutter run
```

## 📚 Documentation

- [Database Schema](docs/database-schema.md)
- [Firebase Setup](backend/docs/FIREBASE_AUTH_SETUP.md)
- [API Documentation](http://192.168.1.16:8000/docs) (when running)
