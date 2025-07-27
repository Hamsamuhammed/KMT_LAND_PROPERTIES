from fastapi import APIRouter, UploadFile
from app.services.media import save_media, list_media

router = APIRouter()

@router.post("/media/upload")
async def upload_media(file: UploadFile):
    file_path = save_media(file)
    return {"msg": "تم رفع الملف", "path": file_path}

@router.get("/media/list")
def get_media_list():
    return {"files": list_media()}
