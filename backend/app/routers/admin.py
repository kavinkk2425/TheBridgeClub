import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import require_role

router = APIRouter(prefix="/admin", tags=["Admin Dashboard & Management"])

@router.get("/stats")
def get_admin_stats(user: dict = Depends(require_role(["admin"]))):
    total_students = sum(1 for p in db.profiles if p["role"] == "student")
    total_alumni = sum(1 for p in db.profiles if p["role"] == "alumni")
    verified_alumni = sum(1 for a in db.alumni_details if a.get("verification_status") == "verified")
    pending_alumni = sum(1 for a in db.alumni_details if a.get("verification_status") == "pending")
    total_mentorship = len(db.mentorship_requests)
    total_jobs = len(db.jobs)
    total_events = len(db.events)
    total_resources = len(db.career_resources)

    return {
        "total_students": total_students,
        "total_alumni": total_alumni,
        "verified_alumni": verified_alumni,
        "pending_alumni": pending_alumni,
        "total_mentorship_requests": total_mentorship,
        "total_jobs_and_internships": total_jobs,
        "total_events": total_events,
        "total_resources": total_resources
    }

@router.get("/pending-verifications")
def get_pending_verifications(user: dict = Depends(require_role(["admin"]))):
    pending = []
    for detail in db.alumni_details:
        if detail.get("verification_status") == "pending":
            profile = next((p for p in db.profiles if p["id"] == detail["profile_id"]), None)
            dept = next((d for d in db.departments if d["id"] == profile.get("department_id")), None) if profile else None
            pending.append({
                "alumni_detail_id": detail["id"],
                "profile_id": detail["profile_id"],
                "full_name": profile["full_name"] if profile else "Unknown",
                "email": profile["email"] if profile else "",
                "graduation_year": detail.get("graduation_year"),
                "degree": detail.get("degree", "B.E."),
                "department_name": dept["name"] if dept else "Engineering",
                "current_company": detail.get("current_company"),
                "designation": detail.get("designation"),
                "work_location": detail.get("work_location"),
                "linkedin_url": detail.get("linkedin_url", "")
            })
    return pending

@router.post("/verify-alumni/{profile_id}")
def verify_alumni(profile_id: str, action: str, user: dict = Depends(require_role(["admin"]))):
    # action: approve or reject
    detail = next((a for a in db.alumni_details if a["profile_id"] == profile_id), None)
    if not detail:
        raise HTTPException(status_code=404, detail="Alumni record not found")
    
    new_status = "verified" if action == "approve" else "rejected"
    detail["verification_status"] = new_status
    if new_status == "verified":
        detail["is_mentor_available"] = True

    # Audit log
    db.audit_logs.append({
        "id": str(uuid.uuid4()),
        "admin_id": user["id"],
        "admin_name": user["full_name"],
        "action": f"ALUMNI_{new_status.upper()}",
        "target_type": "alumni",
        "target_id": profile_id,
        "details": f"Alumnus {new_status} by admin {user['full_name']}.",
        "created_at": "2026-11-06T12:00:00Z"
    })

    # Notify alumnus
    msg = "Your alumni profile has been successfully verified! You can now participate in mentorship and review requests." if new_status == "verified" else "Your alumni verification request was not approved."
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": profile_id,
        "title": f"Alumni Verification {new_status.title()}",
        "message": msg,
        "notification_type": "system",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": f"Alumni has been {new_status}", "verification_status": new_status}

@router.get("/audit-logs")
def get_audit_logs(user: dict = Depends(require_role(["admin"]))):
    return db.audit_logs
