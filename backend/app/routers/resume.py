import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user, require_role
from app.schemas import ResumeReviewCreateRequest, ResumeFeedbackCreateRequest

router = APIRouter(prefix="/resume", tags=["Feature 8: Resume & Interview Preparation"])

@router.get("/requests")
def get_resume_requests(user: dict = Depends(get_current_user)):
    role = user["role"]
    if role == "student":
        reqs = [r for r in db.resume_requests if r["student_id"] == user["id"]]
    elif role == "alumni":
        reqs = [r for r in db.resume_requests if r["alumni_id"] == user["id"]]
    else:
        reqs = db.resume_requests

    # Enrich with feedback if available
    enriched = []
    for r in reqs:
        fb = next((f for f in db.resume_feedback if f["resume_request_id"] == r["id"]), None)
        enriched.append({
            **r,
            "feedback": fb
        })
    return enriched

@router.post("/requests")
def submit_resume_review(payload: ResumeReviewCreateRequest, user: dict = Depends(require_role(["student"]))):
    alumnus = next((p for p in db.profiles if p["id"] == payload.alumni_id and p["role"] == "alumni"), None)
    if not alumnus:
        raise HTTPException(status_code=404, detail="Selected alumnus not found")

    req_id = str(uuid.uuid4())
    new_req = {
        "id": req_id,
        "student_id": user["id"],
        "student_name": user["full_name"],
        "student_email": user["email"],
        "alumni_id": alumnus["id"],
        "alumni_name": alumnus["full_name"],
        "target_role": payload.target_role,
        "request_notes": payload.request_notes or "",
        "resume_file_url": payload.resume_file_url,
        "file_name": payload.file_name or "Student_Resume.pdf",
        "status": "pending",
        "created_at": "2026-11-06T12:00:00Z"
    }
    db.resume_requests.insert(0, new_req)

    # Notify Alumnus
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": alumnus["id"],
        "title": f"New Resume Review Request from {user['full_name']}",
        "message": f"Target Role: {payload.target_role}. Please review and provide feedback.",
        "notification_type": "resume",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": "Resume review request submitted successfully!", "request": new_req}

@router.post("/requests/{request_id}/feedback")
def submit_feedback(
    request_id: str,
    payload: ResumeFeedbackCreateRequest,
    user: dict = Depends(require_role(["alumni", "admin"]))
):
    req = next((r for r in db.resume_requests if r["id"] == request_id), None)
    if not req:
        raise HTTPException(status_code=404, detail="Resume request not found")

    if user["role"] == "alumni" and req["alumni_id"] != user["id"]:
        raise HTTPException(status_code=403, detail="Unauthorized to submit feedback for another alumni's request")

    # Update or add feedback
    fb = next((f for f in db.resume_feedback if f["resume_request_id"] == request_id), None)
    if fb:
        fb["suggestions"] = payload.suggestions
        fb["recommendations"] = payload.recommendations
        fb["interview_tips"] = payload.interview_tips
        fb["rating"] = payload.rating
    else:
        fb = {
            "id": str(uuid.uuid4()),
            "resume_request_id": request_id,
            "alumni_id": user["id"],
            "alumni_name": user["full_name"],
            "suggestions": payload.suggestions,
            "recommendations": payload.recommendations or "",
            "interview_tips": payload.interview_tips or "",
            "rating": payload.rating,
            "created_at": "2026-11-06T12:00:00Z"
        }
        db.resume_feedback.append(fb)

    req["status"] = payload.status or "feedback_provided"

    # Notify student
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": req["student_id"],
        "title": "Resume Feedback Received!",
        "message": f"{user['full_name']} provided comprehensive feedback and tips on your resume.",
        "notification_type": "resume",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": "Feedback submitted successfully!", "feedback": fb, "request_status": req["status"]}

@router.patch("/requests/{request_id}/status")
def update_status(
    request_id: str,
    status: str,
    user: dict = Depends(require_role(["alumni", "admin"]))
):
    req = next((r for r in db.resume_requests if r["id"] == request_id), None)
    if not req:
        raise HTTPException(status_code=404, detail="Resume request not found")
    req["status"] = status
    return {"message": f"Status updated to {status}", "status": status}
