from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.db.session import SessionLocal
from app.crud.user import get_all_users, create_user

router = APIRouter()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@router.get("/users")
def list_users(db: Session = Depends(get_db)):
    return get_all_users(db)

@router.post("/users")
def add_user(user: dict, db: Session = Depends(get_db)):
    return create_user(db, user)
