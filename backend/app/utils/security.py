from passlib.context import CryptContext
from fastapi import Request, HTTPException
import time

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
RATE_LIMIT = {}

def get_password_hash(password):
    return pwd_context.hash(password)

def verify_password(plain_password, hashed_password):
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
