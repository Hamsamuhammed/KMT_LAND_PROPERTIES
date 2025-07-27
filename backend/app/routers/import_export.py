from fastapi import APIRouter, UploadFile, File
from app.services.import_service import import_properties
from app.services.export_service import export_properties

router = APIRouter(
    prefix="/import_export",
    tags=["Import/Export"],
)

@router.post("/import")
async def import_properties_endpoint(file: UploadFile = File(...)):
    return await import_properties(file)

@router.get("/export")
async def export_properties_endpoint():
    return export_properties()
