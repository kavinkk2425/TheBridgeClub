import uuid
from fastapi import APIRouter, HTTPException, Depends, status
from app.schemas import LoginRequest, StudentRegisterRequest, AlumniRegisterRequest, AuthResponse, UserProfileResponse
from app.database import db
from app.auth import create_access_token, get_current_user

router = APIRouter(prefix="/auth", tags=["Authentication"])

@router.post("/login", response_model=AuthResponse)
def login(payload: LoginRequest):
    # Match user by email
    user = next((p for p in db.profiles if p["email"].lower() == payload.email.lower()), None)
    
    # If not found or test mock: Check if role matches requested login system
    if not user:
        # If user logs in with sample email, provision or reject
        if payload.role == "admin" and "admin" in payload.email:
            user = next((p for p in db.profiles if p["role"] == "admin"), None)
        elif payload.role == "alumni" and ("alumni" in payload.email or "karthik" in payload.email):
            user = next((p for p in db.profiles if p["role"] == "alumni"), None)
        elif payload.role == "student":
            user = next((p for p in db.profiles if p["role"] == "student"), None)
        else:
            raise HTTPException(status_code=400, detail="Invalid email or password.")

    if payload.role and user["role"] != payload.role:
        raise HTTPException(status_code=403, detail=f"Account is registered as {user['role']}, not {payload.role}.")

    # Generate token
    token = create_access_token({"sub": user["id"], "role": user["role"], "email": user["email"]})
    
    # Attach details
    student_info = next((s for s in db.student_details if s["profile_id"] == user["id"]), None)
    alumni_info = next((a for a in db.alumni_details if a["profile_id"] == user["id"]), None)

    return {
        "access_token": token,
        "token_type": "bearer",
        "user": {
            **user,
            "student_details": student_info,
            "alumni_details": alumni_info
        }
    }

@router.post("/register/student", response_model=AuthResponse)
def register_student(payload: StudentRegisterRequest):
    # Check if already exists
    existing = next((p for p in db.profiles if p["email"].lower() == payload.email.lower()), None)
    if existing:
        raise HTTPException(status_code=400, detail="An account with this email already exists.")
    
    profile_id = str(uuid.uuid4())
    new_profile = {
        "id": profile_id,
        "email": payload.email,
        "full_name": payload.full_name,
        "role": "student",
        "avatar_url": "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150",
        "phone": "+91 94400 00000",
        "bio": f"Engineering student, {payload.career_interest}",
        "department_id": payload.department_id,
        "created_at": "2026-11-06T00:00:00Z"
    }
    db.profiles.append(new_profile)

    new_student_detail = {
        "id": str(uuid.uuid4()),
        "profile_id": profile_id,
        "register_number": payload.register_number,
        "degree": "B.E.",
        "batch_year": payload.batch_year,
        "current_semester": 6,
        "cgpa": 8.0,
        "linkedin_url": "",
        "github_url": "",
        "resume_url": "",
        "career_interest": payload.career_interest or "Software Engineering",
        "profile_completion": 65
    }
    db.student_details.append(new_student_detail)

    token = create_access_token({"sub": profile_id, "role": "student", "email": payload.email})
    return {
        "access_token": token,
        "token_type": "bearer",
        "user": {
            **new_profile,
            "student_details": new_student_detail,
            "alumni_details": None
        }
    }

@router.post("/register/alumni", response_model=AuthResponse)
def register_alumni(payload: AlumniRegisterRequest):
    existing = next((p for p in db.profiles if p["email"].lower() == payload.email.lower()), None)
    if existing:
        raise HTTPException(status_code=400, detail="An account with this email already exists.")

    profile_id = str(uuid.uuid4())
    new_profile = {
        "id": profile_id,
        "email": payload.email,
        "full_name": payload.full_name,
        "role": "alumni",
        "avatar_url": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150",
        "phone": "+91 98400 00000",
        "bio": f"{payload.designation} at {payload.current_company}",
        "department_id": payload.department_id,
        "created_at": "2026-11-06T00:00:00Z"
    }
    db.profiles.append(new_profile)

    new_alumni_detail = {
        "id": str(uuid.uuid4()),
        "profile_id": profile_id,
        "graduation_year": payload.graduation_year,
        "degree": payload.degree,
        "current_company": payload.current_company,
        "designation": payload.designation,
        "work_location": payload.work_location,
        "professional_domain": payload.professional_domain,
        "years_of_experience": payload.years_of_experience,
        "linkedin_url": "",
        "verification_status": "pending", # Requires Admin approval
        "is_mentor_available": True,
        "skills": ["Engineering", "Mentoring"]
    }
    db.alumni_details.append(new_alumni_detail)

    # Add admin notification
    db.notifications.append({
        "id": str(uuid.uuid4()),
        "user_id": "a0000000-0000-0000-0000-000000000001",
        "title": "New Alumni Verification Request",
        "message": f"{payload.full_name} ({payload.current_company}, {payload.graduation_year}) registered for alumni verification.",
        "notification_type": "admin",
        "is_read": False,
        "created_at": "2026-11-06T00:00:00Z"
    })

    token = create_access_token({"sub": profile_id, "role": "alumni", "email": payload.email})
    return {
        "access_token": token,
        "token_type": "bearer",
        "user": {
            **new_profile,
            "student_details": None,
            "alumni_details": new_alumni_detail
        }
    }

@router.get("/me", response_model=UserProfileResponse)
def get_me(user: dict = Depends(get_current_user)):
    student_info = next((s for s in db.student_details if s["profile_id"] == user["id"]), None)
    alumni_info = next((a for a in db.alumni_details if a["profile_id"] == user["id"]), None)
    return {
        **user,
        "student_details": student_info,
        "alumni_details": alumni_info
    }
