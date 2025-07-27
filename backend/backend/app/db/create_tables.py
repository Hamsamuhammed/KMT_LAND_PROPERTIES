from app.db.session import engine
from app.models.property import Base as PropertyBase
from app.models.user import Base as UserBase

def create_all_tables():
    PropertyBase.metadata.create_all(bind=engine)
    UserBase.metadata.create_all(bind=engine)

if __name__ == "__main__":
    create_all_tables()
    print("✅ تم إنشاء كل الجداول بنجاح")
