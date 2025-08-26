# backend/app/crud/user.py
from sqlalchemy.orm import Session
from app.models.user import User
from app.schemas.user import UserCreate
from app.db.session import get_db
from app.utils.security import get_password_hash

def create_user(user: UserCreate, db: Session = next(get_db())):
    hashed = get_password_hash(user.password)
    db_user = User(username=user.username, email=user.email, hashed_password=hashed)
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user

def get_user_by_id(user_id: int, db: Session = next(get_db())):
    return db.query(User).filter(User.id == user_id).first()

def get_user_by_email(email: str, db: Session = next(get_db())):
    return db.query(User).filter(User.email == email).first()

def get_all_users(db: Session = next(get_db())):
    return db.query(User).all()
