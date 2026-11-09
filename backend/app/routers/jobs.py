import uuid
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from app.database import db
from app.auth import get_current_user, require_role
from app.schemas import JobCreateRequest, JobApplicationRequest

router = APIRouter(prefix="/jobs", tags=["Feature 3: Jobs & Internships"])

@router.get("/")
def get_jobs(job_type: Optional[str] = None, search: Optional[str] = None, remote_only: Optional[bool] = None):
    results = db.jobs
    if job_type:
        results = [j for j in results if j["job_type"] == job_type]
    if remote_only:
        results = [j for j in results if j.get("is_remote") is True]
    if search:
        q = search.lower()
        results = [
            j for j in results if q in j["title"].lower() or q in j["company_name"].lower() or q in j.get("required_skills", "").lower()
        ]
    return results

@router.post("/")
def create_job(payload: JobCreateRequest, user: dict = Depends(require_role(["alumni", "admin"]))):
    job_id = str(uuid.uuid4())
    new_job = {
        "id": job_id,
        "title": payload.title,
        "company_name": payload.company_name,
        "company_logo_url": f"https://ui-avatars.com/api/?name={payload.company_name}&background=173B70&color=fff",
        "job_type": payload.job_type,
        "location": payload.location,
        "is_remote": payload.is_remote,
        "description": payload.description,
        "requirements": payload.requirements,
        "required_skills": payload.required_skills,
        "salary_or_stipend": payload.salary_or_stipend,
        "application_deadline": payload.application_deadline or "2026-12-31",
        "application_url": payload.application_url or "",
        "status": "open",
        "posted_by": user["id"],
        "created_at": "2026-11-06T00:00:00Z"
    }
    db.jobs.insert(0, new_job)
    return new_job

@router.post("/apply")
def apply_to_job(payload: JobApplicationRequest, user: dict = Depends(require_role(["student"]))):
    job = next((j for j in db.jobs if j["id"] == payload.job_id), None)
    if not job:
        raise HTTPException(status_code=404, detail="Job position not found")

    existing = next((a for a in db.internship_applications if a["job_id"] == payload.job_id and a["student_id"] == user["id"]), None)
    if existing:
        return {"message": "You have already applied for this opening.", "status": existing["status"]}

    app_id = str(uuid.uuid4())
    application = {
        "id": app_id,
        "job_id": payload.job_id,
        "student_id": user["id"],
        "student_name": user["full_name"],
        "resume_url": payload.resume_url,
        "cover_note": payload.cover_note or "",
        "status": "applied",
        "applied_at": "2026-11-06T12:00:00Z"
    }
    db.internship_applications.append(application)

    # Notification to student
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": user["id"],
        "title": f"Application Submitted: {job['title']}",
        "message": f"Your application for {job['title']} at {job['company_name']} has been submitted successfully.",
        "notification_type": "job",
        "is_read": False,
        "created_at": "2026-11-06T12:00:00Z"
    })

    return {"message": "Application submitted successfully!", "application": application}

@router.get("/my-applications")
def get_my_applications(user: dict = Depends(get_current_user)):
    apps = [a for a in db.internship_applications if a["student_id"] == user["id"]]
    enriched = []
    for app in apps:
        job = next((j for j in db.jobs if j["id"] == app["job_id"]), None)
        enriched.append({
            **app,
            "job": job
        })
    return enriched
