from passlib.context import CryptContext
from fastapi import Request, HTTPException
import time
import os

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
RATE_LIMIT = {}

def get_password_hash(password: str) -> str:
    return pwd_context.hash(password)

def verify_password(plain_password: str, hashed_password: str) -> bool:
    return pwd_context.verify(plain_password, hashed_password)

# RateLimiter بسيط لكل IP
def rate_limiter(request: Request):
    ip = request.client.host
    now = time.time()
    times = RATE_LIMIT.get(ip, [])
    times = [t for t in times if now-t < 60]  # 1 دقيقة
    if len(times) >= 20:
        raise HTTPException(status_code=429, detail="Too many requests")
    times.append(now)
    RATE_LIMIT[ip] = times

def create_access_token(data: dict, expires_delta: int = 30):
    """إنشاء JWT token"""
    from jose import JWTError, jwt
    
    to_encode = data.copy()
    expire = time.time() + expires_delta * 60  # دقائق
    
    to_encode.update({"exp": expire})
    secret_key = os.getenv("SECRET_KEY", "your-secret-key-here")
    algorithm = "HS256"
    
    encoded_jwt = jwt.encode(to_encode, secret_key, algorithm=algorithm)
    return encoded_jwt
