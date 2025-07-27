from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.db.session import SessionLocal
from app.crud.property import get_all_properties, create_property

router = APIRouter()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@router.get("/properties")
def list_properties(db: Session = Depends(get_db)):
    return get_all_properties(db)

@router.post("/properties")
def add_property(property: dict, db: Session = Depends(get_db)):
    return create_property(db, property)
