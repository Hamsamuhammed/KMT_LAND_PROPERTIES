from fastapi import APIRouter, Request

router = APIRouter(prefix="/webhook", tags=["Webhook"])

@router.post("/event")
async def receive_event(req: Request):
    data = await req.json()
    # هنا تقدر تضيف logic للرد التلقائي أو تكامل n8n أو AI
    return {"msg": "Webhook event received!", "data": data}
