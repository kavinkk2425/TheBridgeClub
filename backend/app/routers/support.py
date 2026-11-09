import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user, require_role
from app.schemas import SupportRequestCreate, SupportResolveRequest

router = APIRouter(prefix="/support", tags=["Support Requests"])

@router.get("/")
def get_support_requests(user: dict = Depends(get_current_user)):
    if user["role"] == "admin":
        return db.support_requests
    return [s for s in db.support_requests if s["student_id"] == user["id"]]

@router.post("/")
def create_support_ticket(payload: SupportRequestCreate, user: dict = Depends(get_current_user)):
    ticket_id = str(uuid.uuid4())
    ticket = {
        "id": ticket_id,
        "student_id": user["id"],
        "student_name": user["full_name"],
        "category": payload.category,
        "subject": payload.subject,
        "description": payload.description,
        "status": "open",
        "admin_response": "",
        "created_at": "2026-11-06T12:00:00Z"
    }
    db.support_requests.insert(0, ticket)
    return ticket

@router.patch("/{ticket_id}/resolve")
def resolve_ticket(
    ticket_id: str,
    payload: SupportResolveRequest,
    user: dict = Depends(require_role(["admin"]))
):
    ticket = next((t for t in db.support_requests if t["id"] == ticket_id), None)
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found")
    
    ticket["status"] = payload.status
    ticket["admin_response"] = payload.admin_response

    # Notify student
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": ticket["student_id"],
        "title": f"Support Ticket Updated: {ticket['subject'][:30]}...",
        "message": f"Administrator Response: {payload.admin_response}",
        "notification_type": "support",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": "Ticket resolved successfully", "ticket": ticket}
