from app.db.session import engine, Base
from app.models.property import Property

Base.metadata.create_all(bind=engine)

print("✅ تم إنشاء جميع الجداول بنجاح!")
