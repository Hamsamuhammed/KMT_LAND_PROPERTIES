from fastapi import APIRouter, Request
from app.services.social_service import publish_on_facebook, publish_on_telegram, publish_on_whatsapp

router = APIRouter(prefix="/social", tags=["Social"])

@router.post("/facebook")
async def post_fb(req: Request):
    data = await req.json()
    return publish_on_facebook(data)

@router.post("/telegram")
async def post_telegram(req: Request):
    data = await req.json()
    return publish_on_telegram(data)

@router.post("/whatsapp")
async def post_whatsapp(req: Request):
    data = await req.json()
    return publish_on_whatsapp(data)
