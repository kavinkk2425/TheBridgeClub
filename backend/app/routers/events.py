import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user
from app.schemas import EventCreateRequest

router = APIRouter(prefix="/events", tags=["Events & Announcements"])

@router.get("/")
def get_events(event_type: Optional[str] = None):
    results = db.events
    if event_type:
        results = [e for e in results if e["event_type"] == event_type]
    return results

@router.post("/")
def create_event(payload: EventCreateRequest, user: dict = Depends(get_current_user)):
    event_id = str(uuid.uuid4())
    new_event = {
        "id": event_id,
        "title": payload.title,
        "event_type": payload.event_type,
        "description": payload.description,
        "event_date": payload.event_date,
        "location": payload.location,
        "is_online": payload.is_online,
        "meeting_or_venue_link": payload.meeting_or_venue_link or "https://alumni.gceerode.ac.in",
        "registered_count": 0
    }
    db.events.insert(0, new_event)
    return new_event

@router.post("/{event_id}/register")
def register_event(event_id: str, user: dict = Depends(get_current_user)):
    ev = next((e for e in db.events if e["id"] == event_id), None)
    if not ev:
        raise HTTPException(status_code=404, detail="Event not found")
    ev["registered_count"] = ev.get("registered_count", 0) + 1
    return {"message": "Registered for event successfully!", "event": ev}
