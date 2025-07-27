import uuid, hashlib, os

def generate_license(user_id):
    # يولد License Key رقمي فريد لكل مستخدم/شركة
    raw = f"KMT-{user_id}-{os.urandom(8)}"
    return hashlib.sha256(raw.encode()).hexdigest()

def validate_license(license_key):
    # Stub – تحقق من صحة الترخيص بالـ DB
    pass
