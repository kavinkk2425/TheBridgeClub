import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user, require_role
from app.schemas import WebinarCreateRequest

router = APIRouter(prefix="/webinars", tags=["Feature 2: Webinars & Skill Sessions"])

@router.get("/")
def get_webinars(status: Optional[str] = None):
    results = db.webinars
    if status:
        results = [w for w in results if w["status"] == status]
    return results

@router.post("/")
def create_webinar(payload: WebinarCreateRequest, user: dict = Depends(require_role(["alumni", "admin"]))):
    webinar_id = str(uuid.uuid4())
    new_webinar = {
        "id": webinar_id,
        "title": payload.title,
        "description": payload.description,
        "speaker_name": payload.speaker_name,
        "speaker_designation": payload.speaker_designation,
        "speaker_company": payload.speaker_company,
        "speaker_image_url": user.get("avatar_url", ""),
        "webinar_date": payload.webinar_date,
        "duration_minutes": payload.duration_minutes,
        "meeting_link": payload.meeting_link or "https://meet.google.com/gce-session",
        "recording_url": "",
        "banner_url": payload.banner_url or "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600",
        "status": "upcoming",
        "registered_count": 0,
        "created_by": user["id"]
    }
    db.webinars.insert(0, new_webinar)
    return new_webinar

@router.post("/{webinar_id}/register")
def register_for_webinar(webinar_id: str, user: dict = Depends(get_current_user)):
    webinar = next((w for w in db.webinars if w["id"] == webinar_id), None)
    if not webinar:
        raise HTTPException(status_code=404, detail="Webinar not found")

    existing = next((r for r in db.webinar_registrations if r["webinar_id"] == webinar_id and r["user_id"] == user["id"]), None)
    if existing:
        return {"message": "Already registered", "status": "registered"}

    reg = {
        "id": str(uuid.uuid4()),
        "webinar_id": webinar_id,
        "user_id": user["id"],
        "user_name": user["full_name"],
        "registered_at": "2026-11-06T12:00:00Z"
    }
    db.webinar_registrations.append(reg)
    webinar["registered_count"] = webinar.get("registered_count", 0) + 1

    # Notification
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": user["id"],
        "title": f"Registration Confirmed: {webinar['title']}",
        "message": f"You are registered for {webinar['title']}. Meeting link: {webinar.get('meeting_link')}",
        "notification_type": "webinar",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": "Registration successful!", "meeting_link": webinar.get("meeting_link")}

@router.get("/{webinar_id}/is-registered")
def check_registration(webinar_id: str, user: dict = Depends(get_current_user)):
    existing = any(r["webinar_id"] == webinar_id and r["user_id"] == user["id"] for r in db.webinar_registrations)
    return {"is_registered": existing}
