from fastapi import FastAPI, HTTPException
import joblib
import torch
import tensorflow as tf
import re
from transformers import AutoTokenizer, AutoModel

app = FastAPI()

# تحديد الجهاز المستخدم
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

print("Loading models... Please wait.")

# ======================
# 1. تحميل الموديلات (Load Models)
# ======================
model = tf.keras.models.load_model("cyberbullying_model.h5", compile=False)

svm_model = joblib.load("svm_model.pkl")
tfidf = joblib.load("tfidf.pkl")

# ======================
# 2. تحميل التوكانيزر (Custom Tokenizer)
# ======================
tokenizer = AutoTokenizer.from_pretrained("./my_tokenizer_files")

# تحميل موديل AraBERT
arabert = AutoModel.from_pretrained(
    "aubmindlab/bert-base-arabertv2"
).to(device)

arabert.eval()

print("Status: Models and Custom Tokenizer loaded successfully!")

# ======================
# 3. تنظيف النص (Normalization)
# ======================
def normalize_arabic(text):
    text = str(text)

    text = re.sub("[إأآا]", "ا", text)
    text = re.sub("ى", "ي", text)
    text = re.sub("ة", "ه", text)

    text = re.sub(r"[^\w\s]", " ", text)

    # حذف التكرارات
    text = re.sub(r"(.)\1+", r"\1", text)

    text = re.sub(r"\s+", " ", text)

    return text.strip()

# ======================
# 4. دالة التوقع (Prediction Function)
# ======================
def predict_text_logic(text):

    clean = normalize_arabic(text)

    # استخراج الـ Embeddings
    inputs = tokenizer(
        [clean],
        return_tensors="pt",
        truncation=True,
        padding=True,
        max_length=128
    ).to(device)

    with torch.no_grad():
        outputs = arabert(**inputs)
        emb = outputs.last_hidden_state[:, 0, :].cpu().numpy()

    # تجهيز المدخلات للموديل
    emb_reshaped = emb.reshape(1, 768, 1)

    tfidf_feat = tfidf.transform([clean])

    svm_prob = svm_model.predict_proba(tfidf_feat)

    # التوقع النهائي
    pred = model.predict(
        [emb_reshaped, svm_prob],
        verbose=0
    )[0][0]

    prediction_label = (
        "Cyberbullying"
        if pred > 0.5
        else "Not Cyberbullying"
    )

    return {
        "text": text,
        "prediction": prediction_label,
        "confidence": round(float(pred), 4)
    }

# ======================
# 5. Routes
# ======================
@app.get("/")
def home():
    return {
        "status": "Cyberbullying Detection API is running"
    }

@app.post("/predict")
def predict(data: dict):

    try:
        text = data.get("text", "").strip()

        if not text:
            raise HTTPException(
                status_code=400,
                detail="No text provided"
            )

        return predict_text_logic(text)

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )

# ======================
# Run Server
# ======================
# uvicorn main:app --reload