import uuid
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from app.database import db
from app.auth import get_current_user, require_role
from app.schemas import MentorshipCreateRequest, MentorshipStatusUpdateRequest

router = APIRouter(prefix="/mentorship", tags=["Feature 7: One-to-One Mentorship"])

@router.get("/requests")
def get_mentorship_requests(user: dict = Depends(get_current_user)):
    role = user["role"]
    if role == "student":
        # Get requests sent by this student
        reqs = [r for r in db.mentorship_requests if r["student_id"] == user["id"]]
    elif role == "alumni":
        # Get requests assigned to this alumnus
        reqs = [r for r in db.mentorship_requests if r["alumni_id"] == user["id"]]
    else:
        # Admin can view all
        reqs = db.mentorship_requests
    return reqs

@router.post("/requests")
def create_mentorship_request(payload: MentorshipCreateRequest, user: dict = Depends(require_role(["student"]))):
    alumnus = next((p for p in db.profiles if p["id"] == payload.alumni_id and p["role"] == "alumni"), None)
    if not alumnus:
        raise HTTPException(status_code=404, detail="Alumnus mentor not found")

    alumni_detail = next((a for a in db.alumni_details if a["profile_id"] == payload.alumni_id), None)
    domain_name = alumni_detail.get("professional_domain", "Engineering") if alumni_detail else "General Mentorship"

    student_detail = next((s for s in db.student_details if s["profile_id"] == user["id"]), None)
    batch = student_detail.get("batch_year", "2023 - 2027") if student_detail else ""

    req_id = str(uuid.uuid4())
    new_req = {
        "id": req_id,
        "student_id": user["id"],
        "student_name": user["full_name"],
        "student_email": user["email"],
        "student_batch": batch,
        "alumni_id": alumnus["id"],
        "alumni_name": alumnus["full_name"],
        "alumni_company": alumni_detail.get("current_company", "") if alumni_detail else "",
        "domain_name": domain_name,
        "goals": payload.goals,
        "message": payload.message or "",
        "status": "pending",
        "meeting_details": "",
        "alumni_notes": "",
        "created_at": "2026-11-06T12:00:00Z"
    }
    db.mentorship_requests.insert(0, new_req)

    # Notify Alumnus
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": alumnus["id"],
        "title": f"New Mentorship Request from {user['full_name']}",
        "message": f"Goals: {payload.goals[:60]}...",
        "notification_type": "mentorship",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": "Mentorship request submitted successfully!", "request": new_req}

@router.patch("/requests/{request_id}/status")
def update_mentorship_status(
    request_id: str,
    payload: MentorshipStatusUpdateRequest,
    user: dict = Depends(require_role(["alumni", "admin"]))
):
    req = next((r for r in db.mentorship_requests if r["id"] == request_id), None)
    if not req:
        raise HTTPException(status_code=404, detail="Mentorship request not found")

    # Check authority
    if user["role"] == "alumni" and req["alumni_id"] != user["id"]:
        raise HTTPException(status_code=403, detail="Unauthorized to update another alumni's request")

    req["status"] = payload.status
    if payload.meeting_details:
        req["meeting_details"] = payload.meeting_details
    if payload.alumni_notes:
        req["alumni_notes"] = payload.alumni_notes

    # Notify Student
    action_text = "accepted" if payload.status == "accepted" else "updated"
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": req["student_id"],
        "title": f"Mentorship Request {action_text.title()}!",
        "message": f"{user['full_name']} has {action_text} your mentorship request. {payload.meeting_details or ''}",
        "notification_type": "mentorship",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": f"Mentorship request marked as {payload.status}", "request": req}
