import os
import uuid
from datetime import datetime, timezone
from typing import Dict, List, Any, Optional
import supabase
from app.config import settings

# Attempt to initialize Supabase client
supabase_client = None
try:
    if settings.SUPABASE_URL and "xyzcompany" not in settings.SUPABASE_URL:
        supabase_client = supabase.create_client(settings.SUPABASE_URL, settings.SUPABASE_ANON_KEY)
except Exception as e:
    print(f"Supabase client initialization notice: {e}. Using resilient local store.")

# Resilient high-fidelity data repository
class LocalDataStore:
    def __init__(self):
        self.profiles: List[Dict[str, Any]] = []
        self.student_details: List[Dict[str, Any]] = []
        self.alumni_details: List[Dict[str, Any]] = []
        self.departments: List[Dict[str, Any]] = []
        self.domains: List[Dict[str, Any]] = []
        self.skills: List[Dict[str, Any]] = []
        self.student_skills: List[Dict[str, Any]] = []
        self.alumni_skills: List[Dict[str, Any]] = []
        self.mentorship_requests: List[Dict[str, Any]] = []
        self.resume_requests: List[Dict[str, Any]] = []
        self.resume_feedback: List[Dict[str, Any]] = []
        self.webinars: List[Dict[str, Any]] = []
        self.webinar_registrations: List[Dict[str, Any]] = []
        self.jobs: List[Dict[str, Any]] = []
        self.internship_applications: List[Dict[str, Any]] = []
        self.workshops: List[Dict[str, Any]] = []
        self.workshop_registrations: List[Dict[str, Any]] = []
        self.scholarships: List[Dict[str, Any]] = []
        self.career_roadmaps: List[Dict[str, Any]] = []
        self.roadmap_milestones: List[Dict[str, Any]] = []
        self.exam_resources: List[Dict[str, Any]] = []
        self.discussion_groups: List[Dict[str, Any]] = []
        self.discussion_members: List[Dict[str, Any]] = []
        self.discussion_posts: List[Dict[str, Any]] = []
        self.discussion_replies: List[Dict[str, Any]] = []
        self.startup_ideas: List[Dict[str, Any]] = []
        self.career_resources: List[Dict[str, Any]] = []
        self.events: List[Dict[str, Any]] = []
        self.event_registrations: List[Dict[str, Any]] = []
        self.notifications: List[Dict[str, Any]] = []
        self.achievements: List[Dict[str, Any]] = []
        self.support_requests: List[Dict[str, Any]] = []
        self.file_metadata: List[Dict[str, Any]] = []
        self.audit_logs: List[Dict[str, Any]] = []
        self.seed_defaults()

    def seed_defaults(self):
        # Departments
        self.departments = [
            {"id": "d1111111-1111-1111-1111-111111111111", "name": "Computer Science and Engineering", "code": "CSE", "description": "Department of CSE, GCE Erode"},
            {"id": "d2222222-2222-2222-2222-222222222222", "name": "Electronics and Communication Engineering", "code": "ECE", "description": "Department of ECE, GCE Erode"},
            {"id": "d3333333-3333-3333-3333-333333333333", "name": "Electrical and Electronics Engineering", "code": "EEE", "description": "Department of EEE, GCE Erode"},
            {"id": "d4444444-4444-4444-4444-444444444444", "name": "Mechanical Engineering", "code": "MECH", "description": "Department of Mechanical Engineering, GCE Erode"},
            {"id": "d5555555-5555-5555-5555-555555555555", "name": "Civil Engineering", "code": "CIVIL", "description": "Department of Civil Engineering, GCE Erode"},
            {"id": "d6666666-6666-6666-6666-666666666666", "name": "Information Technology", "code": "IT", "description": "Department of IT, GCE Erode"},
            {"id": "d7777777-7777-7777-7777-777777777777", "name": "Automobile Engineering", "code": "AUTO", "description": "Department of Automobile Engineering, GCE Erode"}
        ]

        # Domains
        self.domains = [
            {"id": "m1111111-1111-1111-1111-111111111111", "name": "Software Development", "description": "Full-stack, Mobile, and Web Engineering", "icon": "code"},
            {"id": "m2222222-2222-2222-2222-222222222222", "name": "Cloud Computing", "description": "AWS, Azure, GCP, DevOps and Infrastructure", "icon": "cloud"},
            {"id": "m3333333-3333-3333-3333-333333333333", "name": "Data Engineering", "description": "Big Data, Spark, Kafka, SQL and Pipelines", "icon": "storage"},
            {"id": "m4444444-4444-4444-4444-444444444444", "name": "AI & Machine Learning", "description": "Deep Learning, NLP, Computer Vision and LLMs", "icon": "psychology"},
            {"id": "m5555555-5555-5555-5555-555555555555", "name": "Cybersecurity", "description": "Network Security, Ethical Hacking and Infosec", "icon": "security"},
            {"id": "m6666666-6666-6666-6666-666666666666", "name": "VLSI & Embedded Systems", "description": "Hardware Design, IoT, Firmware and Microcontrollers", "icon": "memory"}
        ]

        # Skills
        self.skills = [
            {"id": "s0111111-1111-1111-1111-111111111111", "name": "Python", "category": "Programming Language"},
            {"id": "s0222222-2222-2222-2222-222222222222", "name": "Flutter & Dart", "category": "Mobile App Development"},
            {"id": "s0333333-3333-3333-3333-333333333333", "name": "Java", "category": "Programming Language"},
            {"id": "s0444444-4444-4444-4444-444444444444", "name": "SQL & PostgreSQL", "category": "Database"},
            {"id": "s0555555-5555-5555-5555-555555555555", "name": "AWS Cloud", "category": "Cloud & DevOps"},
            {"id": "s0666666-6666-6666-6666-666666666666", "name": "FastAPI & REST", "category": "Backend Framework"},
            {"id": "s0777777-7777-7777-7777-777777777777", "name": "Machine Learning", "category": "Data Science"},
            {"id": "s0888888-8888-8888-8888-888888888888", "name": "Docker & Kubernetes", "category": "DevOps"},
            {"id": "s0999999-9999-9999-9999-999999999999", "name": "Data Structures & Algorithms", "category": "Core CS"},
            {"id": "s1000000-0000-0000-0000-000000000000", "name": "React & TypeScript", "category": "Frontend"}
        ]

        # Profiles
        self.profiles = [
            {
                "id": "a0000000-0000-0000-0000-000000000001",
                "email": "admin@gceerode.ac.in",
                "full_name": "Dr. S. Sundararajan",
                "role": "admin",
                "avatar_url": "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150",
                "phone": "+91 94431 00001",
                "bio": "Dean & Chief Administrator, Alumni Relations, GCE Erode",
                "department_id": "d1111111-1111-1111-1111-111111111111",
                "created_at": "2025-01-01T00:00:00Z"
            },
            {
                "id": "b0000000-0000-0000-0000-000000000001",
                "email": "karthik.s@alumni.gceerode.ac.in",
                "full_name": "Karthik Subburaj",
                "role": "alumni",
                "avatar_url": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150",
                "phone": "+91 98401 11223",
                "bio": "Staff Software Engineer at Google | Batch of 2017 CSE | Mentoring GCE juniors.",
                "department_id": "d1111111-1111-1111-1111-111111111111",
                "created_at": "2025-01-10T00:00:00Z"
            },
            {
                "id": "b0000000-0000-0000-0000-000000000002",
                "email": "priya.raman@alumni.gceerode.ac.in",
                "full_name": "Priya Ramanathan",
                "role": "alumni",
                "avatar_url": "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=150",
                "phone": "+91 98402 33445",
                "bio": "Senior Cloud Solutions Architect at AWS | Batch of 2018 ECE.",
                "department_id": "d2222222-2222-2222-2222-222222222222",
                "created_at": "2025-01-12T00:00:00Z"
            },
            {
                "id": "b0000000-0000-0000-0000-000000000003",
                "email": "aravind.kumar@alumni.gceerode.ac.in",
                "full_name": "Aravind Kumar",
                "role": "alumni",
                "avatar_url": "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150",
                "phone": "+91 98403 55667",
                "bio": "Lead Data Engineer at Microsoft | Batch of 2016 CSE | Azure Synapse & Big Data.",
                "department_id": "d1111111-1111-1111-1111-111111111111",
                "created_at": "2025-01-14T00:00:00Z"
            },
            {
                "id": "b0000000-0000-0000-0000-000000000004",
                "email": "ananya.s@alumni.gceerode.ac.in",
                "full_name": "Ananya Sridharan",
                "role": "alumni",
                "avatar_url": "https://images.unsplash.com/photo-1580489944761-15a19d654956?w=150",
                "phone": "+91 98404 77889",
                "bio": "AI Research Scientist at Nvidia | Batch of 2019 ECE | Computer Vision and LLMs.",
                "department_id": "d2222222-2222-2222-2222-222222222222",
                "created_at": "2025-01-15T00:00:00Z"
            },
            {
                "id": "b0000000-0000-0000-0000-000000000005",
                "email": "rajesh.mech@alumni.gceerode.ac.in",
                "full_name": "Rajesh Kanna",
                "role": "alumni",
                "avatar_url": "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150",
                "phone": "+91 98405 99001",
                "bio": "Automotive Systems Specialist at Bosch India | Batch of 2021 MECH.",
                "department_id": "d4444444-4444-4444-4444-444444444444",
                "created_at": "2025-02-01T00:00:00Z"
            },
            {
                "id": "c0000000-0000-0000-0000-000000000001",
                "email": "rahul.student@gceerode.ac.in",
                "full_name": "Rahul Kannan",
                "role": "student",
                "avatar_url": "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150",
                "phone": "+91 97911 22334",
                "bio": "Final Year CSE Student at GCE Erode. Enthusiastic about Full-Stack, Flutter and Cloud.",
                "department_id": "d1111111-1111-1111-1111-111111111111",
                "created_at": "2025-01-18T00:00:00Z"
            },
            {
                "id": "c0000000-0000-0000-0000-000000000002",
                "email": "meera.student@gceerode.ac.in",
                "full_name": "Meera Sivakumar",
                "role": "student",
                "avatar_url": "https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150",
                "phone": "+91 97911 44556",
                "bio": "Third Year ECE Student. Interested in IoT, AI and Embedded Hardware.",
                "department_id": "d2222222-2222-2222-2222-222222222222",
                "created_at": "2025-01-20T00:00:00Z"
            }
        ]

        # Student Details
        self.student_details = [
            {
                "id": "st111111-1111-1111-1111-111111111111",
                "profile_id": "c0000000-0000-0000-0000-000000000001",
                "register_number": "730421104045",
                "degree": "B.E. Computer Science and Engineering",
                "batch_year": "2023 - 2027",
                "current_semester": 6,
                "cgpa": 8.85,
                "linkedin_url": "https://linkedin.com/in/rahul-kannan-gce",
                "github_url": "https://github.com/rahulkannan",
                "resume_url": "https://storage.supabase.co/resumes/rahul_resume.pdf",
                "career_interest": "Software Development & Cloud Engineering",
                "profile_completion": 85
            },
            {
                "id": "st222222-2222-2222-2222-222222222222",
                "profile_id": "c0000000-0000-0000-0000-000000000002",
                "register_number": "730422106032",
                "degree": "B.E. Electronics and Communication",
                "batch_year": "2024 - 2028",
                "current_semester": 4,
                "cgpa": 9.10,
                "linkedin_url": "https://linkedin.com/in/meera-siva-gce",
                "github_url": "https://github.com/meerasiva",
                "resume_url": "https://storage.supabase.co/resumes/meera_resume.pdf",
                "career_interest": "AI/ML & Embedded Systems",
                "profile_completion": 70
            }
        ]

        # Alumni Details
        self.alumni_details = [
            {
                "id": "al111111-1111-1111-1111-111111111111",
                "profile_id": "b0000000-0000-0000-0000-000000000001",
                "graduation_year": 2017,
                "degree": "B.E. CSE",
                "current_company": "Google",
                "designation": "Staff Software Engineer",
                "work_location": "Bengaluru, India",
                "professional_domain": "Software Development",
                "domain_id": "m1111111-1111-1111-1111-111111111111",
                "years_of_experience": 8.5,
                "linkedin_url": "https://linkedin.com/in/karthiksubburaj",
                "verification_status": "verified",
                "is_mentor_available": True,
                "skills": ["Python", "Data Structures", "System Design", "Cloud"]
            },
            {
                "id": "al222222-2222-2222-2222-222222222222",
                "profile_id": "b0000000-0000-0000-0000-000000000002",
                "graduation_year": 2018,
                "degree": "B.E. ECE",
                "current_company": "Amazon Web Services",
                "designation": "Senior Cloud Solutions Architect",
                "work_location": "Hyderabad, India",
                "professional_domain": "Cloud Computing",
                "domain_id": "m2222222-2222-2222-2222-222222222222",
                "years_of_experience": 7.0,
                "linkedin_url": "https://linkedin.com/in/priyaramanathan",
                "verification_status": "verified",
                "is_mentor_available": True,
                "skills": ["AWS", "DevOps", "Terraform", "Kubernetes"]
            },
            {
                "id": "al333333-3333-3333-3333-333333333333",
                "profile_id": "b0000000-0000-0000-0000-000000000003",
                "graduation_year": 2016,
                "degree": "B.E. CSE",
                "current_company": "Microsoft",
                "designation": "Lead Data Engineer",
                "work_location": "Bengaluru, India",
                "professional_domain": "Data Engineering",
                "domain_id": "m3333333-3333-3333-3333-333333333333",
                "years_of_experience": 9.0,
                "linkedin_url": "https://linkedin.com/in/aravindkumar-data",
                "verification_status": "verified",
                "is_mentor_available": True,
                "skills": ["Python", "Spark", "Kafka", "SQL"]
            },
            {
                "id": "al444444-4444-4444-4444-444444444444",
                "profile_id": "b0000000-0000-0000-0000-000000000004",
                "graduation_year": 2019,
                "degree": "B.E. ECE",
                "current_company": "Nvidia",
                "designation": "AI Research Scientist",
                "work_location": "Bengaluru, India",
                "professional_domain": "AI & Machine Learning",
                "domain_id": "m4444444-4444-4444-4444-444444444444",
                "years_of_experience": 6.0,
                "linkedin_url": "https://linkedin.com/in/ananyasridhar",
                "verification_status": "verified",
                "is_mentor_available": True,
                "skills": ["PyTorch", "Deep Learning", "Computer Vision", "LLMs"]
            },
            {
                "id": "al555555-5555-5555-5555-555555555555",
                "profile_id": "b0000000-0000-0000-0000-000000000005",
                "graduation_year": 2021,
                "degree": "B.E. MECH",
                "current_company": "Bosch India",
                "designation": "Automotive Systems Specialist",
                "work_location": "Coimbatore, India",
                "professional_domain": "Embedded & Automotive",
                "domain_id": "m6666666-6666-6666-6666-666666666666",
                "years_of_experience": 4.0,
                "linkedin_url": "https://linkedin.com/in/rajeshkanna-bosch",
                "verification_status": "pending",
                "is_mentor_available": False,
                "skills": ["CAN Bus", "Embedded C", "AUTOSAR", "IoT"]
            }
        ]

        # Webinars
        self.webinars = [
            {
                "id": "w1111111-1111-1111-1111-111111111111",
                "title": "Cracking FAANG Software Engineering Interviews",
                "description": "Comprehensive session by Google Staff Engineer on DSA patterns, system design, and behavioral rounds.",
                "speaker_name": "Karthik Subburaj",
                "speaker_designation": "Staff Software Engineer",
                "speaker_company": "Google",
                "speaker_image_url": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150",
                "webinar_date": "2026-11-12T18:00:00Z",
                "duration_minutes": 90,
                "meeting_link": "https://meet.google.com/gce-faang-prep",
                "recording_url": "",
                "banner_url": "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600",
                "status": "upcoming",
                "registered_count": 84
            },
            {
                "id": "w2222222-2222-2222-2222-222222222222",
                "title": "Building Scalable Serverless Architectures on AWS",
                "description": "Learn AWS Lambda, DynamoDB, API Gateway and Terraform with real enterprise case studies.",
                "speaker_name": "Priya Ramanathan",
                "speaker_designation": "Senior Cloud Architect",
                "speaker_company": "Amazon Web Services",
                "speaker_image_url": "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=150",
                "webinar_date": "2026-11-18T17:30:00Z",
                "duration_minutes": 75,
                "meeting_link": "https://meet.google.com/aws-gce-cloud",
                "recording_url": "",
                "banner_url": "https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=600",
                "status": "upcoming",
                "registered_count": 62
            },
            {
                "id": "w3333333-3333-3333-3333-333333333333",
                "title": "Modern Big Data Engineering with Spark & Kafka",
                "description": "Recorded session on building real-time data streaming pipelines and data lakehouses.",
                "speaker_name": "Aravind Kumar",
                "speaker_designation": "Lead Data Engineer",
                "speaker_company": "Microsoft",
                "speaker_image_url": "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150",
                "webinar_date": "2026-10-25T18:00:00Z",
                "duration_minutes": 90,
                "meeting_link": "",
                "recording_url": "https://storage.supabase.co/webinar-videos/spark_kafka_gce.mp4",
                "banner_url": "https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=600",
                "status": "completed",
                "registered_count": 115
            }
        ]

        # Jobs & Internships
        self.jobs = [
            {
                "id": "j1111111-1111-1111-1111-111111111111",
                "title": "Software Development Intern (Summer 2026)",
                "company_name": "Zoho Corporation",
                "company_logo_url": "https://logo.clearbit.com/zoho.com",
                "job_type": "internship",
                "location": "Chennai, Tamil Nadu",
                "is_remote": False,
                "description": "Build high-throughput backend services and web applications with Zoho's core product teams.",
                "requirements": "Proficiency in Java or Python, strong algorithmic thinking, and understanding of database systems.",
                "required_skills": "Java, Python, SQL, DSA",
                "salary_or_stipend": "₹35,000 / month",
                "application_deadline": "2026-12-15",
                "application_url": "https://careers.zoho.com",
                "status": "open",
                "posted_by": "b0000000-0000-0000-0000-000000000001",
                "created_at": "2026-10-28T00:00:00Z"
            },
            {
                "id": "j2222222-2222-2222-2222-222222222222",
                "title": "Graduate Cloud Support Engineer",
                "company_name": "Amazon Web Services (AWS)",
                "company_logo_url": "https://logo.clearbit.com/amazon.com",
                "job_type": "full_time",
                "location": "Bengaluru, Karnataka",
                "is_remote": True,
                "description": "Architectural troubleshooting and assisting high-profile enterprise customers running AWS workloads.",
                "requirements": "Strong fundamentals in Linux, TCP/IP networking, and basic scripting in Python or Bash.",
                "required_skills": "AWS, Linux, Networking, Python",
                "salary_or_stipend": "₹14,50,000 LPA",
                "application_deadline": "2026-12-30",
                "application_url": "https://amazon.jobs",
                "status": "open",
                "posted_by": "b0000000-0000-0000-0000-000000000002",
                "created_at": "2026-10-30T00:00:00Z"
            },
            {
                "id": "j3333333-3333-3333-3333-333333333333",
                "title": "Data Engineering Trainee",
                "company_name": "Microsoft IDC",
                "company_logo_url": "https://logo.clearbit.com/microsoft.com",
                "job_type": "full_time",
                "location": "Hyderabad / Bengaluru",
                "is_remote": False,
                "description": "Join the Azure Data Platform team building modern enterprise analytical lakehouses.",
                "requirements": "Solid understanding of relational schemas, SQL, and Python PySpark dataframes.",
                "required_skills": "Python, SQL, Apache Spark, Azure",
                "salary_or_stipend": "₹18,00,000 LPA",
                "application_deadline": "2026-11-25",
                "application_url": "https://careers.microsoft.com",
                "status": "open",
                "posted_by": "b0000000-0000-0000-0000-000000000003",
                "created_at": "2026-11-01T00:00:00Z"
            }
        ]

        # Workshops
        self.workshops = [
            {
                "id": "wk111111-1111-1111-1111-111111111111",
                "title": "Hands-on Production Flutter App Bootcamp",
                "description": "Intensive 2-day workshop building full-stack Flutter apps with Riverpod and FastAPI backend.",
                "trainer_name": "Karthik Subburaj & Alumni Tech Team",
                "trainer_organization": "GCE Erode Coding Club",
                "schedule_date": "2026-11-14T09:30:00Z",
                "duration_hours": 8.0,
                "venue_or_link": "GCE Erode Main Seminar Hall / Online Stream",
                "materials_url": "https://storage.supabase.co/workshop-materials/flutter_bootcamp_slides.pdf",
                "max_participants": 120,
                "registered_count": 92,
                "status": "upcoming"
            },
            {
                "id": "wk222222-2222-2222-2222-222222222222",
                "title": "AWS Cloud Practitioner & Architect Immersion",
                "description": "Interactive labs covering VPC, EC2, S3, IAM, and cloud security best practices.",
                "trainer_name": "Priya Ramanathan",
                "trainer_organization": "AWS Community Builders",
                "schedule_date": "2026-11-22T10:00:00Z",
                "duration_hours": 6.0,
                "venue_or_link": "ECE Department Audio Visual Lab",
                "materials_url": "https://storage.supabase.co/workshop-materials/aws_lab_guide.pdf",
                "max_participants": 80,
                "registered_count": 55,
                "status": "upcoming"
            }
        ]

        # Scholarships
        self.scholarships = [
            {
                "id": "sc111111-1111-1111-1111-111111111111",
                "title": "GCE Erode Alumni Excellence Scholarship",
                "provider_name": "GCE Alumni Association Trust",
                "description": "Annual merit scholarship awarding top performing engineering students across all 7 departments.",
                "eligibility": "CGPA > 8.5, family income criteria applicable, active participation in college technical societies.",
                "amount_or_grant": "₹50,000 per student / year",
                "application_deadline": "2026-12-15",
                "official_link": "https://alumni.gceerode.ac.in/scholarships",
                "category": "Alumni Merit Grant",
                "is_saved": True
            },
            {
                "id": "sc222222-2222-2222-2222-222222222222",
                "title": "Tamil Nadu Post-Matric Engineering Fellowship",
                "provider_name": "Government of Tamil Nadu",
                "description": "State scholarship supporting meritorious backward and rural government engineering students.",
                "eligibility": "Enrolled in full-time B.E. at government engineering colleges in Tamil Nadu.",
                "amount_or_grant": "Full Tuition & Hostel Grant",
                "application_deadline": "2027-01-10",
                "official_link": "https://tnscholarships.gov.in",
                "category": "Government Welfare",
                "is_saved": False
            },
            {
                "id": "sc333333-3333-3333-3333-333333333333",
                "title": "Google Women in Tech Fellowship 2026",
                "provider_name": "Google APAC",
                "description": "Global mentorship and financial grant aimed at empowering female undergraduate engineers.",
                "eligibility": "Female students in 2nd or 3rd year engineering with strong computer science fundamentals.",
                "amount_or_grant": "₹1,50,000 + Google Mentorship",
                "application_deadline": "2026-11-30",
                "official_link": "https://buildyourfuture.withgoogle.com",
                "category": "Diversity & Innovation",
                "is_saved": False
            }
        ]

        # Career Roadmaps & Milestones
        self.career_roadmaps = [
            {
                "id": "rm111111-1111-1111-1111-111111111111",
                "domain_name": "Software Development",
                "title": "Full-Stack Software Engineer Roadmap",
                "description": "Master frontend, backend APIs, relational databases, and cloud deployment from ground up.",
                "total_milestones": 5,
                "difficulty_level": "Beginner to Advanced",
                "estimated_months": 6,
                "icon": "code"
            },
            {
                "id": "rm222222-2222-2222-2222-222222222222",
                "domain_name": "Data Engineering",
                "title": "Data Engineer & Big Data Specialist",
                "description": "Comprehensive pipeline from Python/SQL to Apache Spark, Kafka, Snowflake, and DBT.",
                "total_milestones": 5,
                "difficulty_level": "Intermediate to Advanced",
                "estimated_months": 7,
                "icon": "storage"
            },
            {
                "id": "rm333333-3333-3333-3333-333333333333",
                "domain_name": "AI & Machine Learning",
                "title": "AI / ML & Deep Learning Engineer",
                "description": "Math fundamentals, Scikit-learn, PyTorch, Large Language Models, and MLOps deployment.",
                "total_milestones": 5,
                "difficulty_level": "Intermediate to Advanced",
                "estimated_months": 8,
                "icon": "psychology"
            }
        ]

        self.roadmap_milestones = [
            {
                "id": "ms111111-1111-1111-1111-111111111111",
                "roadmap_id": "rm111111-1111-1111-1111-111111111111",
                "step_order": 1,
                "milestone_title": "Core CS & Data Structures",
                "description": "Arrays, Linked Lists, Trees, Graphs, Sorting and Dynamic Programming.",
                "required_skills": "DSA, Complexity Analysis",
                "learning_resources": "LeetCode Curated 75, NeetCode Roadmap",
                "is_completed": True
            },
            {
                "id": "ms222222-2222-2222-2222-222222222222",
                "roadmap_id": "rm111111-1111-1111-1111-111111111111",
                "step_order": 2,
                "milestone_title": "Backend Engineering & REST APIs",
                "description": "FastAPI/Node.js, PostgreSQL relational design, authentication and indexing.",
                "required_skills": "FastAPI, PostgreSQL, JWT",
                "learning_resources": "FastAPI Official Docs, PostgreSQL Tutorial",
                "is_completed": True
            },
            {
                "id": "ms333333-3333-3333-3333-333333333333",
                "roadmap_id": "rm111111-1111-1111-1111-111111111111",
                "step_order": 3,
                "milestone_title": "Modern Mobile & Web Frontend",
                "description": "Flutter responsive architecture, Riverpod state management, Material 3 UI.",
                "required_skills": "Flutter, Dart, Riverpod",
                "learning_resources": "Flutter Official Codelabs",
                "is_completed": False
            },
            {
                "id": "ms444444-4444-4444-4444-444444444444",
                "roadmap_id": "rm111111-1111-1111-1111-111111111111",
                "step_order": 4,
                "milestone_title": "Cloud Deployment & CI/CD",
                "description": "Docker containers, GitHub Actions, AWS EC2 and Supabase backend services.",
                "required_skills": "Docker, AWS, CI/CD",
                "learning_resources": "Docker Getting Started Guide",
                "is_completed": False
            },
            {
                "id": "ms555555-5555-5555-5555-555555555555",
                "roadmap_id": "rm111111-1111-1111-1111-111111111111",
                "step_order": 5,
                "milestone_title": "System Design & Mock Interviews",
                "description": "Scalability, Load Balancing, Caching (Redis), CAP Theorem, and interview mock rounds.",
                "required_skills": "High Level Design, Microservices",
                "learning_resources": "Designing Data-Intensive Applications",
                "is_completed": False
            }
        ]

        # Mentorship Requests
        self.mentorship_requests = [
            {
                "id": "mr111111-1111-1111-1111-111111111111",
                "student_id": "c0000000-0000-0000-0000-000000000001",
                "student_name": "Rahul Kannan",
                "student_email": "rahul.student@gceerode.ac.in",
                "student_batch": "2023 - 2027",
                "alumni_id": "b0000000-0000-0000-0000-000000000001",
                "alumni_name": "Karthik Subburaj",
                "alumni_company": "Google",
                "domain_name": "Software Development",
                "goals": "Targeting Google and Product Companies for campus placements.",
                "message": "Hello Karthik anna, I would appreciate guidance on DSA preparation and structuring my projects for senior software engineer reviews.",
                "status": "accepted",
                "meeting_details": "Google Meet: https://meet.google.com/xyz-mentor-call on Saturday 5:00 PM",
                "alumni_notes": "Reviewed initial background. Let us review the top 50 LeetCode patterns together.",
                "created_at": "2026-11-01T10:00:00Z"
            }
        ]

        # Resume Requests
        self.resume_requests = [
            {
                "id": "rr111111-1111-1111-1111-111111111111",
                "student_id": "c0000000-0000-0000-0000-000000000001",
                "student_name": "Rahul Kannan",
                "student_email": "rahul.student@gceerode.ac.in",
                "alumni_id": "b0000000-0000-0000-0000-000000000001",
                "alumni_name": "Karthik Subburaj",
                "target_role": "Associate Software Engineer",
                "request_notes": "Please review my resume formatting, project bullet points and ATS score.",
                "resume_file_url": "https://storage.supabase.co/resumes/rahul_resume_v2.pdf",
                "file_name": "Rahul_Kannan_SDE_Resume.pdf",
                "status": "feedback_provided",
                "created_at": "2026-11-02T11:00:00Z"
            }
        ]

        # Resume Feedback
        self.resume_feedback = [
            {
                "id": "rf111111-1111-1111-1111-111111111111",
                "resume_request_id": "rr111111-1111-1111-1111-111111111111",
                "alumni_id": "b0000000-0000-0000-0000-000000000001",
                "alumni_name": "Karthik Subburaj",
                "suggestions": "Strong technical foundation. Emphasize quantifiable metrics in your project descriptions (e.g. reduced latency by 35%, served 1000+ users).",
                "recommendations": "Reorder your skills section: place Languages & Frameworks first, followed by Cloud & Databases. Keep formatting single-column ATS friendly.",
                "interview_tips": "Practice thinking out loud during system design rounds. For DSA, always state the brute-force time complexity first before giving optimal O(N) solution.",
                "rating": 5,
                "created_at": "2026-11-03T15:30:00Z"
            }
        ]

        # Exam Resources
        self.exam_resources = [
            {
                "id": "ex111111-1111-1111-1111-111111111111",
                "exam_type": "TNPSC",
                "title": "TNPSC Combined Engineering Services (CESE) - Complete Syllabus & Strategy",
                "category": "study_plan",
                "description": "Detailed breakdown of Paper 1 (Civil/Mech/EEE/ECE) and Paper 2 (General Studies).",
                "file_url": "https://storage.supabase.co/career-documents/tnpsc_cese_guide.pdf",
                "year_or_session": "2026"
            },
            {
                "id": "ex222222-2222-2222-2222-222222222222",
                "exam_type": "TNPSC",
                "title": "TNPSC Group 1 & 2 Preliminary Solved Question Papers (2020-2025)",
                "category": "pyq",
                "description": "Compilation of previous 5 years question papers with bilingual solutions (Tamil & English).",
                "file_url": "https://storage.supabase.co/career-documents/tnpsc_pyq_solved.pdf",
                "year_or_session": "2025"
            },
            {
                "id": "ex333333-3333-3333-3333-333333333333",
                "exam_type": "UPSC",
                "title": "UPSC Indian Engineering Services (IES/ESE) Preparation Roadmap",
                "category": "study_plan",
                "description": "Technical engineering masterclass by GCE Erode alumni who cleared ESE.",
                "file_url": "https://storage.supabase.co/career-documents/upsc_ies_roadmap.pdf",
                "year_or_session": "2026"
            },
            {
                "id": "ex444444-4444-4444-4444-444444444444",
                "exam_type": "SSC",
                "title": "SSC CGL General Intelligence & Quantitative Aptitude Practice Sets",
                "category": "practice_test",
                "description": "10 full-length timed mock tests with detailed answer keys.",
                "file_url": "https://storage.supabase.co/career-documents/ssc_cgl_quant_mock.pdf",
                "year_or_session": "2026"
            }
        ]

        # Discussion Groups & Posts
        self.discussion_groups = [
            {
                "id": "dg111111-1111-1111-1111-111111111111",
                "name": "Competitive Programming & DSA Club",
                "description": "Daily LeetCode discussions, weekly contest solutions, and algorithms deep dives.",
                "member_count": 142
            },
            {
                "id": "dg222222-2222-2222-2222-222222222222",
                "name": "Cloud & DevOps Builders",
                "description": "Discussing Docker, Kubernetes, AWS architectures, CI/CD pipelines and certifications.",
                "member_count": 88
            },
            {
                "id": "dg333333-3333-3333-3333-333333333333",
                "name": "GCE Erode UPSC & TNPSC Study Circle",
                "description": "Peer group sharing daily current affairs, government gazette notifications, and mock tests.",
                "member_count": 95
            }
        ]

        self.discussion_posts = [
            {
                "id": "dp111111-1111-1111-1111-111111111111",
                "group_id": "dg111111-1111-1111-1111-111111111111",
                "author_id": "c0000000-0000-0000-0000-000000000001",
                "author_name": "Rahul Kannan",
                "title": "How to tackle Dynamic Programming on Trees?",
                "content": "I have been practicing LeetCode hard problems on trees with DP. What is the standard mental model for subproblem memoization on tree nodes?",
                "likes_count": 14,
                "replies_count": 1,
                "created_at": "2026-11-04T08:30:00Z"
            }
        ]

        self.discussion_replies = [
            {
                "id": "dr111111-1111-1111-1111-111111111111",
                "post_id": "dp111111-1111-1111-1111-111111111111",
                "author_id": "b0000000-0000-0000-0000-000000000001",
                "author_name": "Karthik Subburaj",
                "content": "Always think of Post-order traversal (DFS). Compute the results of the left and right children first, then combine them to form the current node state. Check out Problem 124 (Binary Tree Maximum Path Sum) as the canonical example!",
                "created_at": "2026-11-04T09:15:00Z"
            }
        ]

        # Startup Ideas
        self.startup_ideas = [
            {
                "id": "su111111-1111-1111-1111-111111111111",
                "student_id": "c0000000-0000-0000-0000-000000000001",
                "author_name": "Rahul Kannan",
                "title": "AgriSense: IoT Smart Irrigation for Erode Turmeric Farmers",
                "industry": "AgriTech & IoT",
                "summary": "Automated soil moisture sensing and solar pump valve control using low-cost ESP32 microcontrollers.",
                "problem_statement": "Turmeric farmers in Erode district face severe water scarcity and uneven drip flow, leading to 25% yield loss.",
                "solution": "IoT telemetry nodes sending moisture & soil pH data to a mobile dashboard that automatically opens irrigation valves.",
                "funding_stage": "Prototype Stage",
                "looking_for_mentor": True,
                "likes_count": 38,
                "created_at": "2026-10-20T10:00:00Z"
            }
        ]

        # Career Resources (12 Categories)
        self.career_resources = [
            {
                "id": "cr011111-1111-1111-1111-111111111111",
                "category": "Technical Interview Questions",
                "title": "Top 100 SDE Interview Coding Questions with Explanations",
                "description": "Curated DSA problems frequently asked in Amazon, Zoho, Cisco and Google interviews.",
                "resource_type": "pdf",
                "file_url": "https://storage.supabase.co/learning-resources/top_100_sde.pdf",
                "file_size": "3.8 MB",
                "download_count": 240
            },
            {
                "id": "cr022222-2222-2222-2222-222222222222",
                "category": "Python",
                "title": "Python for Production & FastAPI Handbook",
                "description": "Clean code best practices, async/await, Pydantic, SQLAlchemy and typing in Python.",
                "resource_type": "pdf",
                "file_url": "https://storage.supabase.co/learning-resources/python_fastapi_guide.pdf",
                "file_size": "2.1 MB",
                "download_count": 195
            },
            {
                "id": "cr033333-3333-3333-3333-333333333333",
                "category": "SQL",
                "title": "The Ultimate PostgreSQL Query Optimization & Indexing Guide",
                "description": "Deep dive into EXPLAIN ANALYZE, B-Tree vs GIN indexes, partitioning and query tuning.",
                "resource_type": "pdf",
                "file_url": "https://storage.supabase.co/learning-resources/postgres_mastery.pdf",
                "file_size": "1.9 MB",
                "download_count": 310
            },
            {
                "id": "cr044444-4444-4444-4444-444444444444",
                "category": "Data Structures and Algorithms",
                "title": "Visual Algorithms and Graph Theory Cheatsheet",
                "description": "BFS, DFS, Dijkstra, Bellman-Ford, Kruskals, Floyd-Warshall with clear diagrams.",
                "resource_type": "pdf",
                "file_url": "https://storage.supabase.co/learning-resources/dsa_cheatsheet.pdf",
                "file_size": "4.2 MB",
                "download_count": 450
            },
            {
                "id": "cr055555-5555-5555-5555-555555555555",
                "category": "Cloud Computing",
                "title": "AWS Certified Solutions Architect Associate Study Notes",
                "description": "Comprehensive notes covering VPC, S3, IAM, CloudFront, Route53, ECS and RDS.",
                "resource_type": "pdf",
                "file_url": "https://storage.supabase.co/learning-resources/aws_saa_notes.pdf",
                "file_size": "5.1 MB",
                "download_count": 180
            },
            {
                "id": "cr066666-6666-6666-6666-666666666666",
                "category": "Resume Templates",
                "title": "Single-Column Harvard & Tech ATS Resume Template",
                "description": "Clean LaTeX and Word resume template proven to pass 99% of Applicant Tracking Systems.",
                "resource_type": "doc",
                "file_url": "https://storage.supabase.co/learning-resources/ats_resume_template.docx",
                "file_size": "0.4 MB",
                "download_count": 620
            },
            {
                "id": "cr077777-7777-7777-7777-777777777777",
                "category": "Aptitude",
                "title": "Quantitative Aptitude & Logical Reasoning Master Formulae",
                "description": "Shortcuts for speed math, percentages, time and work, permutation & combination.",
                "resource_type": "pdf",
                "file_url": "https://storage.supabase.co/learning-resources/quant_aptitude.pdf",
                "file_size": "2.6 MB",
                "download_count": 380
            },
            {
                "id": "cr088888-8888-8888-8888-888888888888",
                "category": "Communication Skills",
                "title": "Professional Email Writing & Corporate Etiquette for Freshers",
                "description": "Templates for reach-outs, cold emailing alumni, interview follow-ups and offer negotiations.",
                "resource_type": "pdf",
                "file_url": "https://storage.supabase.co/learning-resources/corporate_communication.pdf",
                "file_size": "1.2 MB",
                "download_count": 210
            }
        ]

        # Events & Announcements
        self.events = [
            {
                "id": "ev111111-1111-1111-1111-111111111111",
                "title": "GCE Erode Annual Global Alumni Reunion 2026",
                "event_type": "meetup",
                "description": "Annual gathering of all alumni batches to inaugurate the Bridge Club 2.0 innovation lab.",
                "event_date": "2026-11-20T10:00:00Z",
                "location": "GCE Erode College Auditorium",
                "is_online": False,
                "meeting_or_venue_link": "https://alumni.gceerode.ac.in/reunion2026",
                "registered_count": 320
            },
            {
                "id": "ev222222-2222-2222-2222-222222222222",
                "title": "Campus Placement Drive: Zoho & Cognizant Phase-1",
                "event_type": "career_fair",
                "description": "Placement registrations open for 2027 graduating batch. Coding round dates announced.",
                "event_date": "2026-11-15T09:00:00Z",
                "location": "Auditorium & Computer Lab 1",
                "is_online": False,
                "meeting_or_venue_link": "https://placement.gceerode.ac.in/apply",
                "registered_count": 210
            }
        ]

        # Achievements
        self.achievements = [
            {
                "id": "ac111111-1111-1111-1111-111111111111",
                "user_id": "c0000000-0000-0000-0000-000000000001",
                "user_name": "Rahul Kannan",
                "user_type": "student",
                "title": "1st Prize - Smart India Hackathon 2025",
                "description": "Built an AI telemetry dispatch system for emergency municipal response in smart cities.",
                "achievement_date": "2025-09-20",
                "category": "National Hackathon"
            },
            {
                "id": "ac222222-2222-2222-2222-222222222222",
                "user_id": "b0000000-0000-0000-0000-000000000001",
                "user_name": "Karthik Subburaj",
                "user_type": "alumni",
                "title": "Google Engineering Excellence Award 2025",
                "description": "Awarded for leading the migration of core indexing pipeline to distributed streaming.",
                "achievement_date": "2025-08-10",
                "category": "Corporate Recognition"
            }
        ]

        # Support Requests
        self.support_requests = [
            {
                "id": "sr111111-1111-1111-1111-111111111111",
                "student_id": "c0000000-0000-0000-0000-000000000001",
                "student_name": "Rahul Kannan",
                "category": "Mentorship Query",
                "subject": "Request for Mock Interview in Cloud Architecture",
                "description": "I have an upcoming interview with AWS next month. Could an alumni mentor arrange a 45-minute technical system design mock?",
                "status": "resolved",
                "admin_response": "Assigned mentor Priya Ramanathan (AWS Senior Cloud Architect). Please check your mentorship tab for meeting link.",
                "created_at": "2026-11-01T12:00:00Z"
            }
        ]

        # Notifications
        self.notifications = [
            {
                "id": "nt111111-1111-1111-1111-111111111111",
                "user_id": "c0000000-0000-0000-0000-000000000001",
                "title": "Mentorship Accepted!",
                "message": "Karthik Subburaj (Google) accepted your mentorship request. Check details in Mentorship tab.",
                "notification_type": "mentorship",
                "is_read": False,
                "created_at": "2026-11-05T14:00:00Z"
            },
            {
                "id": "nt222222-2222-2222-2222-222222222222",
                "user_id": "c0000000-0000-0000-0000-000000000001",
                "title": "Resume Feedback Received",
                "message": "Alumni feedback has been published on your resume request for Associate SDE.",
                "notification_type": "resume",
                "is_read": False,
                "created_at": "2026-11-05T16:30:00Z"
            },
            {
                "id": "nt333333-3333-3333-3333-333333333333",
                "user_id": "c0000000-0000-0000-0000-000000000001",
                "title": "New Internship Alert",
                "message": "Zoho Corporation posted Summer 2026 Software Development Internship.",
                "notification_type": "job",
                "is_read": True,
                "created_at": "2026-11-04T10:00:00Z"
            }
        ]

        # Audit Logs
        self.audit_logs = [
            {
                "id": "ad111111-1111-1111-1111-111111111111",
                "admin_id": "a0000000-0000-0000-0000-000000000001",
                "admin_name": "Dr. S. Sundararajan",
                "action": "ALUMNI_VERIFIED",
                "target_type": "alumni",
                "target_id": "b0000000-0000-0000-0000-000000000001",
                "details": "Verified Karthik Subburaj (Batch 2017) after degree verification.",
                "created_at": "2026-10-15T11:00:00Z"
            }
        ]

db = LocalDataStore()
