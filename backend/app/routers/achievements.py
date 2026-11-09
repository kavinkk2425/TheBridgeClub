import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user
from app.schemas import AchievementCreateRequest

router = APIRouter(prefix="/achievements", tags=["Achievements"])

@router.get("/")
def get_achievements(user_type: Optional[str] = None):
    results = db.achievements
    if user_type:
        results = [a for a in results if a.get("user_type") == user_type]
    return results

@router.post("/")
def add_achievement(payload: AchievementCreateRequest, user: dict = Depends(get_current_user)):
    ach_id = str(uuid.uuid4())
    new_ach = {
        "id": ach_id,
        "user_id": user["id"],
        "user_name": user["full_name"],
        "user_type": user["role"],
        "title": payload.title,
        "description": payload.description,
        "achievement_date": payload.achievement_date or "2026-11-06",
        "category": payload.category
    }
    db.achievements.insert(0, new_ach)
    return new_ach
