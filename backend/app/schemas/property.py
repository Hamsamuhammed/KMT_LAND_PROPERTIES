# backend/app/schemas/property.py
from pydantic import BaseModel

class PropertyBase(BaseModel):
    title: str
    description: str
    location: str
    area: float
    price: float

class PropertyCreate(PropertyBase):
    pass

class PropertyRead(PropertyBase):
    id: int
    is_available: bool
    owner_id: int

    class Config:
        orm_mode = True
