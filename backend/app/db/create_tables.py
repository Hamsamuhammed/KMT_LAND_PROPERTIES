# backend/app/db/create_tables.py
from app.db.base import Base
from app.models.user import User
from app.models.property import Property
from app.db.session import engine

def create_all_tables():
    Base.metadata.create_all(bind=engine)

if __name__ == "__main__":
    create_all_tables()
