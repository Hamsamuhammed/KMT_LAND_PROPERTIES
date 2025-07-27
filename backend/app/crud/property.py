# backend/app/crud/property.py
from sqlalchemy.orm import Session
from app.models.property import Property
from app.schemas.property import PropertyCreate
from app.db.session import get_db

def create_property(property: PropertyCreate, db: Session = next(get_db())):
    db_property = Property(**property.dict())
    db.add(db_property)
    db.commit()
    db.refresh(db_property)
    return db_property

def get_property_by_id(property_id: int, db: Session = next(get_db())):
    return db.query(Property).filter(Property.id == property_id).first()
