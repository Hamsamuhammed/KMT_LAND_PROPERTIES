from fastapi import FastAPI
from app.routers.user import router as user_router
from app.routers.property import router as property_router
from app.routers.policy import router as policy_router

app = FastAPI(
    title="KMT Land Properties API",
    description="API متكامل لمنصة KMT العقارية الذكية"
)

app.include_router(user_router, prefix="/api/v1")
app.include_router(property_router, prefix="/api/v1")
app.include_router(policy_router, prefix="/api/v1")
