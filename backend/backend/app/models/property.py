from sqlalchemy import Column, Integer, String, Float, ForeignKey
from app.db.base_class import Base

class Property(Base):
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    description = Column(String)
    location = Column(String, index=True)
    price = Column(Float)
    area = Column(Float)
    rooms = Column(Integer)
    bathrooms = Column(Integer)
    owner_id = Column(Integer, ForeignKey("user.id"))
