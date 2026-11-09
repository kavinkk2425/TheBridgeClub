from fastapi import APIRouter, Query, Depends, HTTPException
from typing import Optional, List, Dict, Any
from app.database import db
from app.auth import get_current_user

router = APIRouter(prefix="/alumni", tags=["Feature 1: Smart Alumni Matching"])

@router.get("/")
def get_alumni_list(
    search: Optional[str] = None,
    department_id: Optional[str] = None,
    graduation_year: Optional[int] = None,
    company: Optional[str] = None,
    domain: Optional[str] = None,
    skill: Optional[str] = None,
    verified_only: bool = True
):
    results = []
    for profile in db.profiles:
        if profile["role"] != "alumni":
            continue

        detail = next((a for a in db.alumni_details if a["profile_id"] == profile["id"]), None)
        if not detail:
            continue

        if verified_only and detail.get("verification_status") != "verified":
            continue

        # Department filter
        if department_id and profile.get("department_id") != department_id:
            continue

        # Year filter
        if graduation_year and detail.get("graduation_year") != graduation_year:
            continue

        # Company filter
        if company and company.lower() not in detail.get("current_company", "").lower():
            continue

        # Domain filter
        if domain and domain.lower() not in detail.get("professional_domain", "").lower():
            continue

        # Skill filter
        if skill:
            skills = [s.lower() for s in detail.get("skills", [])]
            if not any(skill.lower() in s for s in skills):
                continue

        # Search query (name, company, domain, bio)
        if search:
            query = search.lower()
            name_match = query in profile["full_name"].lower()
            comp_match = query in detail.get("current_company", "").lower()
            dom_match = query in detail.get("professional_domain", "").lower()
            bio_match = query in profile.get("bio", "").lower()
            skills_match = any(query in s.lower() for s in detail.get("skills", []))
            if not (name_match or comp_match or dom_match or bio_match or skills_match):
                continue

        # Resolve department name
        dept = next((d for d in db.departments if d["id"] == profile.get("department_id")), None)
        dept_name = dept["name"] if dept else "Engineering"

        results.append({
            "profile_id": profile["id"],
            "full_name": profile["full_name"],
            "email": profile["email"],
            "avatar_url": profile["avatar_url"],
            "phone": profile.get("phone", ""),
            "bio": profile.get("bio", ""),
            "department_name": dept_name,
            "department_id": profile.get("department_id"),
            "graduation_year": detail.get("graduation_year"),
            "degree": detail.get("degree", "B.E."),
            "current_company": detail.get("current_company"),
            "designation": detail.get("designation"),
            "work_location": detail.get("work_location"),
            "professional_domain": detail.get("professional_domain"),
            "years_of_experience": detail.get("years_of_experience"),
            "linkedin_url": detail.get("linkedin_url"),
            "verification_status": detail.get("verification_status"),
            "is_mentor_available": detail.get("is_mentor_available", True),
            "skills": detail.get("skills", [])
        })

    return results

@router.get("/recommendations")
def get_recommendations(user: dict = Depends(get_current_user)):
    # Calculate smart matches based on student's department or career interest
    student_detail = next((s for s in db.student_details if s["profile_id"] == user["id"]), None)
    interest = student_detail.get("career_interest", "").lower() if student_detail else ""
    dept_id = user.get("department_id")

    recommended = []
    for profile in db.profiles:
        if profile["role"] != "alumni":
            continue
        detail = next((a for a in db.alumni_details if a["profile_id"] == profile["id"]), None)
        if not detail or detail.get("verification_status") != "verified":
            continue

        score = 0
        if dept_id and profile.get("department_id") == dept_id:
            score += 2
        
        domain = detail.get("professional_domain", "").lower()
        if interest and (interest in domain or domain in interest):
            score += 3

        dept = next((d for d in db.departments if d["id"] == profile.get("department_id")), None)
        recommended.append({
            "profile_id": profile["id"],
            "full_name": profile["full_name"],
            "avatar_url": profile["avatar_url"],
            "current_company": detail.get("current_company"),
            "designation": detail.get("designation"),
            "professional_domain": detail.get("professional_domain"),
            "graduation_year": detail.get("graduation_year"),
            "department_name": dept["name"] if dept else "Engineering",
            "years_of_experience": detail.get("years_of_experience"),
            "match_score": score,
            "skills": detail.get("skills", [])
        })

    # Sort descending by score
    recommended.sort(key=lambda x: x["match_score"], reverse=True)
    return recommended[:6]

@router.get("/{profile_id}")
def get_alumni_profile(profile_id: str):
    profile = next((p for p in db.profiles if p["id"] == profile_id and p["role"] == "alumni"), None)
    if not profile:
        raise HTTPException(status_code=404, detail="Alumnus not found")
    
    detail = next((a for a in db.alumni_details if a["profile_id"] == profile_id), None)
    dept = next((d for d in db.departments if d["id"] == profile.get("department_id")), None)
    
    return {
        "profile": profile,
        "alumni_details": detail,
        "department": dept
    }
