from fastapi import APIRouter
from app.services.crm_service import list_clients, add_client

router = APIRouter(prefix="/crm", tags=["CRM"])

@router.get("/clients")
def clients():
    return list_clients()

@router.post("/clients")
def add_new_client(data: dict):
    return add_client(data)
