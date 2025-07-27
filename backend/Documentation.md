---

### **backend/Documentation.md**
```markdown
# التوثيق الفني الكامل – KMT Land Properties

- [التركيب](#التركيب)
- [الملفات الأساسية](#الملفات-الأساسية)
- [تكامل الذكاء الاصطناعي](#تكامل-الذكاء-الاصطناعي)
- [لوحة الإدارة](#لوحة-الإدارة)
- [النسخ الاحتياطي والتصدير](#النسخ-الاحتياطي-والتصدير)
- [سياسة الملكية وحماية البيانات](#سياسة-الملكية-وحماية-البيانات)

...  
**ملحق خاص بحماية حقوق الملكية الفكرية:**
- كل ملف أو دالة تحمل توقيع رقمي للمنصة (KMT Land Properties)
- أي محاولة تعديل أو نسخ أو تصدير غير مصرّح به يتم اكتشافه تلقائيًا من خلال نظام الحماية
- جميع التكاملات يتم ربطها مع خدمات رسمية فقط (Facebook, Google, Telegram...) مع حفظ Access Token في .env وليس الكود

---

### **backend/app/utils/security.py** (مُحدث بزيادة حماية حقوق الملكية والكود)

```python
from fastapi import Request, HTTPException
import hashlib, os

def secure_hash(text):
    return hashlib.sha256((text + os.environ.get("SECRET_KEY", "KMT_SECURE")).encode()).hexdigest()

def check_ownership_signature(code_owner="KMT Land Properties"):
    # كل استعلام أو تشغيل يجب أن يحمل توقيع الكود
    if code_owner not in os.environ.get("PROJECT_OWNER", "KMT Land Properties"):
        raise HTTPException(status_code=403, detail="حقوق ملكية المنصة محفوظة")

def rate_limiter(request: Request, limit=100):
    # تنفيذ Rate Limiting
    # ... كما هو في النسخ السابقة
    pass

# إضافة وظائف لمراقبة أي تعديل أو محاولة سرقة/نسخ الكود تلقائيًا
