from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime

# Auth Schemas
class LoginRequest(BaseModel):
    email: str
    password: str
    role: str = "student" # student, alumni, admin

class StudentRegisterRequest(BaseModel):
    email: str
    password: str
    full_name: str
    register_number: str
    department_id: Optional[str] = "d1111111-1111-1111-1111-111111111111"
    batch_year: str = "2023 - 2027"
    career_interest: Optional[str] = "Software Engineering"

class AlumniRegisterRequest(BaseModel):
    email: str
    password: str
    full_name: str
    graduation_year: int
    degree: str = "B.E."
    current_company: str
    designation: str
    professional_domain: str = "Software Development"
    work_location: str = "Bengaluru, India"
    years_of_experience: float = 3.0
    department_id: Optional[str] = "d1111111-1111-1111-1111-111111111111"

class UserProfileResponse(BaseModel):
    id: str
    email: str
    full_name: str
    role: str
    avatar_url: Optional[str] = ""
    phone: Optional[str] = ""
    bio: Optional[str] = ""
    department_id: Optional[str] = None
    created_at: Optional[str] = None
    student_details: Optional[Dict[str, Any]] = None
    alumni_details: Optional[Dict[str, Any]] = None

class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserProfileResponse

# Mentorship Schemas
class MentorshipCreateRequest(BaseModel):
    alumni_id: str
    domain_id: Optional[str] = None
    goals: str
    message: Optional[str] = ""

class MentorshipStatusUpdateRequest(BaseModel):
    status: str # accepted, rejected, completed
    meeting_details: Optional[str] = ""
    alumni_notes: Optional[str] = ""

# Resume Review Schemas
class ResumeReviewCreateRequest(BaseModel):
    alumni_id: str
    target_role: str
    request_notes: Optional[str] = ""
    resume_file_url: str
    file_name: Optional[str] = "Resume.pdf"

class ResumeFeedbackCreateRequest(BaseModel):
    suggestions: str
    recommendations: Optional[str] = ""
    interview_tips: Optional[str] = ""
    rating: int = 5
    status: Optional[str] = "feedback_provided"

# Webinar & Workshop Schemas
class WebinarCreateRequest(BaseModel):
    title: str
    description: str
    speaker_name: str
    speaker_designation: str
    speaker_company: str
    webinar_date: str
    duration_minutes: int = 60
    meeting_link: Optional[str] = ""
    banner_url: Optional[str] = ""

class WorkshopCreateRequest(BaseModel):
    title: str
    description: str
    trainer_name: str
    trainer_organization: str
    schedule_date: str
    duration_hours: float = 4.0
    venue_or_link: str
    materials_url: Optional[str] = ""

# Job / Internship Schemas
class JobCreateRequest(BaseModel):
    title: str
    company_name: str
    job_type: str # internship, full_time, part_time
    location: str
    is_remote: bool = False
    description: str
    requirements: str
    required_skills: str
    salary_or_stipend: str
    application_deadline: Optional[str] = None
    application_url: Optional[str] = ""

class JobApplicationRequest(BaseModel):
    job_id: str
    resume_url: str
    cover_note: Optional[str] = ""

# Discussions
class PostCreateRequest(BaseModel):
    group_id: str
    title: str
    content: str

class ReplyCreateRequest(BaseModel):
    post_id: str
    content: str

# Startup Idea
class StartupCreateRequest(BaseModel):
    title: str
    industry: str
    summary: str
    problem_statement: str
    solution: str
    funding_stage: str = "Idea Stage"

# Support Ticket
class SupportRequestCreate(BaseModel):
    category: str
    subject: str
    description: str

class SupportResolveRequest(BaseModel):
    status: str = "resolved"
    admin_response: str

# Resource Create
class CareerResourceCreate(BaseModel):
    category: str
    title: str
    description: str
    resource_type: str = "pdf"
    file_url: str
    file_size: str = "1.5 MB"

# Event Create
class EventCreateRequest(BaseModel):
    title: str
    event_type: str = "announcement"
    description: str
    event_date: str
    location: str
    is_online: bool = False
    meeting_or_venue_link: Optional[str] = ""

# Achievement Create
class AchievementCreateRequest(BaseModel):
    title: str
    description: str
    category: str
    achievement_date: Optional[str] = None
