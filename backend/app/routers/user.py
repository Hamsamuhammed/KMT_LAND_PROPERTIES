# backend/app/routers/user.py
from fastapi import APIRouter, HTTPException
from app.schemas.user import UserCreate, UserRead
from app.crud.user import create_user, get_user_by_id

router = APIRouter(prefix="/users", tags=["Users"])

@router.post("/", response_model=UserRead)
def add_user(user: UserCreate):
    return create_user(user)

@router.get("/{user_id}", response_model=UserRead)
def read_user(user_id: int):
    user = get_user_by_id(user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    return user
