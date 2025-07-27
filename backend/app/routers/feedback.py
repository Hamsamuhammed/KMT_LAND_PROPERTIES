"""
feedback.py
Router لاستقبال فيدباك العملاء وربطه بقاعدة البيانات والإشعارات الذكية.
(حقوق ملكية KMT Land)
"""
from fastapi import APIRouter, Body, status
from fastapi.responses import JSONResponse
from app.utils.uiux_feedback import save_feedback, analyze_feedback, notify_admin

router = APIRouter(
    prefix="/feedback",
    tags=["Feedback"]
)

@router.post("/", status_code=status.HTTP_201_CREATED)
def submit_feedback(
    user_id: int = Body(...),
    feedback: str = Body(...),
    rating: int = Body(..., ge=1, le=5)
):
    # حفظ الفيدباك وتحليله وإرسال تنبيه للإدارة
    feedback_id = save_feedback(user_id, feedback, rating)
    sentiment = analyze_feedback(feedback)
    notify_admin(user_id, feedback, rating, sentiment)
    return JSONResponse(
        status_code=201,
        content={
            "msg": "شكراً لملاحظاتك! تم استلام الفيدباك بنجاح.",
            "feedback_id": feedback_id,
            "sentiment": sentiment
        }
    )
