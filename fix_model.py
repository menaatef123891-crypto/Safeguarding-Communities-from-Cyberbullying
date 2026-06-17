import h5py
import json

model_path = "cyberbullying_model.h5"

print("جاري تعديل ملف الموديل وحذف time_major...")

try:
    with h5py.File(model_path, "r+") as f:
        if "model_config" in f.attrs:
            # قراءة الإعدادات وتحويلها لقاموس بايثون
            config_bytes = f.attrs["model_config"]
            if isinstance(config_bytes, bytes):
                config_bytes = config_bytes.decode("utf-8")
                
            config = json.loads(config_bytes)
            
            # دالة تكرارية للبحث عن time_major وحذفها
            def remove_time_major(obj):
                if isinstance(obj, dict):
                    if "config" in obj and isinstance(obj["config"], dict):
                        if "time_major" in obj["config"]:
                            del obj["config"]["time_major"]
                            print("-> تم العثور على time_major وحذفها بنجاح!")
                    for key, value in obj.items():
                        remove_time_major(value)
                elif isinstance(obj, list):
                    for item in obj:
                        remove_time_major(item)

            remove_time_major(config)
            
            # إعادة حفظ التعديلات داخل ملف الـ h5
            f.attrs["model_config"] = json.dumps(config).encode("utf-8")
            print("Done! تم إصلاح الملف بنجاح.")
        else:
            print("لم يتم العثور على المكون model_config في هذا الملف.")
except Exception as e:
    print(f"حدث خطأ أثناء التعديل: {e}")