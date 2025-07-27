#!/bin/bash

mkdir -p KMT_LAND_PROPERTIES_realestate/app/models
mkdir -p KMT_LAND_PROPERTIES_realestate/app/db

cat > KMT_LAND_PROPERTIES_realestate/app/models/__init__.py <<EOF
# ملف تهيئة للموديلات
EOF

cat > KMT_LAND_PROPERTIES_realestate/app/models/user.py <<EOF
from sqlalchemy import Column, Integer, String
from app.db.session import Base

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True, index=True)
    password = Column(String)
EOF

cat > KMT_LAND_PROPERTIES_realestate/app/models/property.py <<EOF
from sqlalchemy import Column, Integer, String, Float, ForeignKey
from app.db.session import Base

class Property(Base):
    __tablename__ = "properties"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String)
    description = Column(String)
    price = Column(Float)
    location = Column(String)
    owner_id = Column(Integer, ForeignKey("users.id"))
EOF

cat > KMT_LAND_PROPERTIES_realestate/app/db/__init__.py <<EOF
# ملف تهيئة لقاعدة البيانات
EOF

cat > KMT_LAND_PROPERTIES_realestate/app/db/session.py <<EOF
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
import os

DATABASE_URL = os.getenv("DB_URL", "sqlite:///data/KMT_LAND_PROPERTIES.db")

engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False} if "sqlite" in DATABASE_URL else {})
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
EOF

echo "✅ تم إنشاء الموديلات وقاعدة البيانات تلقائيًا!"
