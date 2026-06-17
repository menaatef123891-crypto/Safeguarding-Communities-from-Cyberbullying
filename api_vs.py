import re
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import joblib
from transformers import AutoModel, AutoTokenizer
import tensorflow as tf
import torch
import uvicorn

app = FastAPI()

# إعدادات الـ CORS لتسمح للفرونت إند بالاتصال بالـ API
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

print("Loading models... Please wait.")

# تحميل الموديلات
model = tf.keras.models.load_model("cyberbullying_model.h5", compile=False)
svm_model = joblib.load("svm_model.pkl")
tfidf = joblib.load("tfidf.pkl")

tokenizer = AutoTokenizer.from_pretrained("./my_tokenizer_files")
arabert = AutoModel.from_pretrained("aubmindlab/bert-base-arabertv2").to(device)
arabert.eval()

print("Status: Models and Custom Tokenizer loaded successfully!")


# دالة تنظيف النص العربي
def normalize_arabic(text):
    text = str(text)
    text = re.sub("[إأآا]", "ا", text)
    text = re.sub("ى", "ي", text)
    text = re.sub("ة", "ه", text)
    text = re.sub(r"[^\w\s]", " ", text)
    text = re.sub(r"(.)\1+", r"\1", text)
    text = re.sub(r"\s+", " ", text)
    return text.strip()


# منطق معالجة النص والتوقع
def predict_text_logic(text):
    clean = normalize_arabic(text)

    inputs = tokenizer(
        [clean],
        return_tensors="pt",
        truncation=True,
        padding=True,
        max_length=128,
    ).to(device)

    with torch.no_grad():
        outputs = arabert(**inputs)
        emb = outputs.last_hidden_state[:, 0, :].cpu().numpy()

    emb_reshaped = emb.reshape(1, 768, 1)
    tfidf_feat = tfidf.transform([clean])
    svm_prob = svm_model.predict_proba(tfidf_feat)

    pred = model.predict([emb_reshaped, svm_prob], verbose=0)[0][0]
    prediction_label = "Cyberbullying" if pred > 0.5 else "Not Cyberbullying"

    return {
        "text": text,
        "prediction": prediction_label,
        "confidence": round(float(pred), 4),
    }


@app.get("/")
def home():
    return {"status": "Cyberbullying Detection API is running"}


@app.post("/predict")
def predict(data: dict):
    try:
        text = data.get("text", "").strip()

        if not text:
            raise HTTPException(status_code=400, detail="No text provided")

        return predict_text_logic(text)

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ==========================================
# تشغيل السيرفر - تأكد من مطابقة اسم الملف
# ==========================================
if __name__ == "__main__":
    # تم تعديل "main:app" إلى "api_vs:app" لتناسب اسم ملفك الحالي
    uvicorn.run("api_vs:app", host="192.168.1.16", port=8000, reload=True)