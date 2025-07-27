from fastapi import APIRouter
from app.services.payment_service import initiate_payment, confirm_payment

router = APIRouter(prefix="/payments", tags=["Payments"])

@router.post("/initiate")
def payment_init(data: dict):
    return initiate_payment(data)

@router.post("/confirm")
def payment_confirm(data: dict):
    return confirm_payment(data)
