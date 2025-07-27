from fastapi import APIRouter
from fastapi.responses import FileResponse

router = APIRouter()

@router.get("/policies/privacy")
def privacy_policy():
    return FileResponse("backend/app/static/policies/privacy_policy.txt")

@router.get("/policies/terms")
def terms_of_use():
    return FileResponse("backend/app/static/policies/terms_of_use.txt")

@router.get("/policies/copyright")
def copyright_notice():
    return FileResponse("backend/app/static/policies/copyright_notice.txt")
