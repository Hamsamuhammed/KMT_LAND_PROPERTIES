from app.db.session import engine
from app.models.user import Base as UserBase
from app.models.property import Base as PropertyBase

UserBase.metadata.create_all(bind=engine)
PropertyBase.metadata.create_all(bind=engine)
