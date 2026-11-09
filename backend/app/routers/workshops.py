import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user, require_role
from app.schemas import WorkshopCreateRequest

router = APIRouter(prefix="/workshops", tags=["Feature 4: Workshops & Bootcamps"])

@router.get("/")
def get_workshops(status: Optional[str] = None):
    results = db.workshops
    if status:
        results = [w for w in results if w["status"] == status]
    return results

@router.post("/")
def create_workshop(payload: WorkshopCreateRequest, user: dict = Depends(require_role(["alumni", "admin"]))):
    workshop_id = str(uuid.uuid4())
    new_workshop = {
        "id": workshop_id,
        "title": payload.title,
        "description": payload.description,
        "trainer_name": payload.trainer_name,
        "trainer_organization": payload.trainer_organization,
        "schedule_date": payload.schedule_date,
        "duration_hours": payload.duration_hours,
        "venue_or_link": payload.venue_or_link,
        "materials_url": payload.materials_url or "https://storage.supabase.co/workshop-materials/slides.pdf",
        "max_participants": 100,
        "registered_count": 0,
        "status": "upcoming",
        "created_by": user["id"]
    }
    db.workshops.insert(0, new_workshop)
    return new_workshop

@router.post("/{workshop_id}/register")
def register_workshop(workshop_id: str, user: dict = Depends(get_current_user)):
    workshop = next((w for w in db.workshops if w["id"] == workshop_id), None)
    if not workshop:
        raise HTTPException(status_code=404, detail="Workshop not found")

    existing = any(r["workshop_id"] == workshop_id and r["user_id"] == user["id"] for r in db.workshop_registrations)
    if existing:
        return {"message": "You are already registered for this bootcamp.", "status": "registered"}

    reg = {
        "id": str(uuid.uuid4()),
        "workshop_id": workshop_id,
        "user_id": user["id"],
        "user_name": user["full_name"],
        "registered_at": "2026-11-06T12:00:00Z"
    }
    db.workshop_registrations.append(reg)
    workshop["registered_count"] = workshop.get("registered_count", 0) + 1

    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": user["id"],
        "title": f"Workshop Confirmed: {workshop['title']}",
        "message": f"Successfully enrolled in {workshop['title']} conducted by {workshop['trainer_name']}.",
        "notification_type": "workshop",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": "Enrolled in workshop successfully!", "materials_url": workshop.get("materials_url")}
