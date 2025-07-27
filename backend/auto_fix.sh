#!/bin/bash
set -e

echo "🔧 Fixing & Creating All Files..."

cd "$(dirname "$0")"

mkdir -p app/db app/models app/routers

cat > app/db/__init__.py << EOF
from .session import SessionLocal, get_db, engine
EOF

cat > app/db/session.py << EOF
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

SQLALCHEMY_DATABASE_URL = "sqlite:///./kmt_land_properties.db"
engine = create_engine(SQLALCHEMY_DATABASE_URL, connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
EOF

cat > app/db/base.py << EOF
from sqlalchemy.orm import declarative_base

Base = declarative_base()
EOF

cat > app/models/user.py << EOF
from sqlalchemy import Column, Integer, String
from app.db.base import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True, index=True)
    email = Column(String, unique=True, index=True)
    hashed_password = Column(String)
EOF

cat > app/models/__init__.py << EOF
from .user import User
EOF

cat > app/routers/users.py << EOF
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.db import get_db
from app.models.user import User

router = APIRouter(prefix="/users", tags=["users"])

@router.get("/")
def read_users(db: Session = Depends(get_db)):
    users = db.query(User).all()
    return users
EOF

cat > app/routers/__init__.py << EOF
from .users import router as users_router
EOF

cat > main.py << EOF
from fastapi import FastAPI
from app.routers import users_router

app = FastAPI()

app.include_router(users_router)
EOF

cat > requirements.txt << EOF
fastapi
uvicorn
sqlalchemy
pydantic
EOF

echo "✅ Done! كل الملفات تم إصلاحها."
