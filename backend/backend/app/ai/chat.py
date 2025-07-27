from fastapi import APIRouter, Request
from fastapi.responses import JSONResponse

router = APIRouter()

@router.post("/api/v1/ai-chat")
async def smart_chat(request: Request):
    data = await request.json()
    prompt = data.get("prompt")
    # Call OpenAI API or local LLM here
    reply = f"ذكاء اصطناعي يرد: {prompt[:100]}"
    return JSONResponse({"reply": reply})
