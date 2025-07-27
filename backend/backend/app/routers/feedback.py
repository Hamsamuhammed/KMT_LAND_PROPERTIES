from fastapi import APIRouter, Request
from fastapi.responses import JSONResponse

router = APIRouter()

@router.post("/api/v1/feedback")
async def receive_feedback(request: Request):
    data = await request.json()
    feedback = data.get("feedback")
    # يمكنك هنا حفظ الـ feedback في قاعدة بيانات أو ملف
    print("Feedback:", feedback)
    return JSONResponse({"msg": "تم الاستلام بنجاح!"})
