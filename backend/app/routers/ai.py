from fastapi import APIRouter, Request
from app.utils.ai_chat import ai_chat_response

router = APIRouter(prefix="/ai", tags=["AI"])

@router.post("/chat")
async def ai_chat(req: Request):
    body = await req.json()
    prompt = body.get("prompt", "")
    if not prompt:
        return {"error": "Prompt is required"}
    reply = ai_chat_response(prompt)
    return {"reply": reply}
