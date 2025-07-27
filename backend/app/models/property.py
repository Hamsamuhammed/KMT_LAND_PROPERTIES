# backend/app/models/property.py
from sqlalchemy import Column, Integer, String, Float, Boolean
from app.db.base import Base

class Property(Base):
    __tablename__ = "properties"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    description = Column(String)
    location = Column(String, index=True)
    area = Column(Float)
    price = Column(Float)
    is_available = Column(Boolean, default=True)
    owner_id = Column(Integer)
