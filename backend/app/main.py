# backend/app/main.py
from fastapi import FastAPI
from app.routers import user, property, ai, payment, crm, social, webhook
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(
    title="KMT Land Properties – Smart Real Estate Platform",
    version="1.0.0"
)

# Middlewares (حماية CORS وRateLimiter إلخ)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ربط جميع المسارات
app.include_router(user.router)
app.include_router(property.router)
app.include_router(ai.router)
app.include_router(payment.router)
app.include_router(crm.router)
app.include_router(social.router)
app.include_router(webhook.router)

@app.get("/")
def root():
    return {"msg": "KMT Land Properties API 🚀"}

# حماية الملكية
@app.on_event("startup")
def copyright_notice():
    print("Copyright © 2025 KMT Land Properties. All rights reserved.")
