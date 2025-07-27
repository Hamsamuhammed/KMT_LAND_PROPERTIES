# backend/app/routers/property.py
from fastapi import APIRouter, HTTPException
from app.schemas.property import PropertyCreate, PropertyRead
from app.crud.property import create_property, get_property_by_id

router = APIRouter(prefix="/properties", tags=["Properties"])

@router.post("/", response_model=PropertyRead)
def add_property(property: PropertyCreate):
    return create_property(property)

@router.get("/{property_id}", response_model=PropertyRead)
def read_property(property_id: int):
    prop = get_property_by_id(property_id)
    if not prop:
        raise HTTPException(status_code=404, detail="Property not found")
    return prop
