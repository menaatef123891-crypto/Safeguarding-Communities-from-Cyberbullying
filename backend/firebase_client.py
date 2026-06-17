import os
import firebase_admin
from firebase_admin import credentials, firestore


def init_firebase():
    if not firebase_admin._apps:
        cred_path = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")
        
        # If env var not set, look for service account JSON in current directory
        if not cred_path:
            possible_paths = [
                "school-app-project-1b758-firebase-adminsdk-fbsvc-01e332cc6e.json",
                "./school-app-project-1b758-firebase-adminsdk-fbsvc-01e332cc6e.json",
            ]
            for path in possible_paths:
                if os.path.exists(path):
                    cred_path = path
                    break
        
        if not cred_path:
            raise RuntimeError(
                "Firebase credentials not found. Set GOOGLE_APPLICATION_CREDENTIALS env var or place service account JSON in the backend directory."
            )
        
        cred = credentials.Certificate(cred_path)
        firebase_admin.initialize_app(cred)
    return firestore.client()


db = init_firebase()


def get_firestore():
    return db
