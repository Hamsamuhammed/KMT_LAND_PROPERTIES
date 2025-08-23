import os
import requests
from fastapi import APIRouter, HTTPException
from app.utils.security import sanitize_input

OPENAI_API_KEY = os.getenv("OPENAI_API_KEY", "")
router = APIRouter(prefix="/ai", tags=["AI"])

@router.post("/chat")
def ai_chat(msg: str):
    msg = sanitize_input(msg)
    if not msg or len(msg) > 500:
        raise HTTPException(status_code=400, detail="Invalid message!")
    try:
        response = requests.post(
            "https://api.openai.com/v1/chat/completions",
            headers={"Authorization": f"Bearer {OPENAI_API_KEY}"},
            json={
                "model": "gpt-3.5-turbo",
                "messages": [{"role": "user", "content": msg}],
                "temperature": 0.7,
            },
            timeout=10
        )
        r = response.json()
        answer = r["choices"][0]["message"]["content"]
        return {"answer": answer}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"AI Error: {e}")
