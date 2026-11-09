from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user

router = APIRouter(prefix="/notifications", tags=["Notifications"])

@router.get("/")
def get_notifications(user: dict = Depends(get_current_user)):
    user_notes = [n for n in db.notifications if n["user_id"] == user["id"]]
    unread_count = sum(1 for n in user_notes if not n.get("is_read", False))
    return {
        "notifications": user_notes,
        "unread_count": unread_count
    }

@router.patch("/{notification_id}/read")
def mark_read(notification_id: str, user: dict = Depends(get_current_user)):
    note = next((n for n in db.notifications if n["id"] == notification_id and n["user_id"] == user["id"]), None)
    if not note:
        raise HTTPException(status_code=404, detail="Notification not found")
    note["is_read"] = True
    return {"message": "Marked as read"}

@router.post("/read-all")
def mark_all_read(user: dict = Depends(get_current_user)):
    for n in db.notifications:
        if n["user_id"] == user["id"]:
            n["is_read"] = True
    return {"message": "All notifications marked as read"}
