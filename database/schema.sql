-- ============================================================================
-- BRIDGE CLUB 2.0 – STUDENT ALUMNI PORTAL (GCE ERODE)
-- SUPABASE POSTGRESQL COMPLETE DATABASE SCHEMA (34 TABLES + RLS + SEED DATA)
-- ============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. PROFILES TABLE (Supabase Auth link & Role-based Access)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id UUID UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    full_name VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('student', 'alumni', 'admin')),
    avatar_url TEXT DEFAULT '',
    phone VARCHAR(30) DEFAULT '',
    bio TEXT DEFAULT '',
    department_id UUID,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 2. DEPARTMENTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(150) NOT NULL UNIQUE,
    code VARCHAR(20) NOT NULL UNIQUE,
    description TEXT DEFAULT '',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Add foreign key constraint to profiles
ALTER TABLE profiles 
    DROP CONSTRAINT IF EXISTS fk_profiles_department;
ALTER TABLE profiles
    ADD CONSTRAINT fk_profiles_department 
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL;

-- ----------------------------------------------------------------------------
-- 3. DOMAINS TABLE (Professional Fields)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS domains (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT DEFAULT '',
    icon VARCHAR(60) DEFAULT 'domain',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 4. SKILLS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL UNIQUE,
    category VARCHAR(100) DEFAULT 'Technical',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 5. STUDENT DETAILS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS student_details (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE CASCADE,
    register_number VARCHAR(50) UNIQUE,
    degree VARCHAR(100) DEFAULT 'B.E.',
    batch_year VARCHAR(20) DEFAULT '2023 - 2027',
    current_semester INT DEFAULT 6,
    cgpa NUMERIC(4,2) DEFAULT 8.50,
    linkedin_url TEXT DEFAULT '',
    github_url TEXT DEFAULT '',
    resume_url TEXT DEFAULT '',
    career_interest TEXT DEFAULT '',
    profile_completion INT DEFAULT 75,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 6. ALUMNI DETAILS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS alumni_details (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE CASCADE,
    graduation_year INT NOT NULL,
    degree VARCHAR(100) DEFAULT 'B.E.',
    current_company VARCHAR(200) NOT NULL,
    designation VARCHAR(150) NOT NULL,
    work_location VARCHAR(150) DEFAULT 'Bengaluru, India',
    professional_domain VARCHAR(150) DEFAULT 'Software Engineering',
    domain_id UUID REFERENCES domains(id) ON DELETE SET NULL,
    years_of_experience NUMERIC(3,1) DEFAULT 3.0,
    linkedin_url TEXT DEFAULT '',
    verification_status VARCHAR(20) DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'rejected')),
    is_mentor_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 7. STUDENT SKILLS (Junction)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS student_skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES student_details(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    proficiency_level VARCHAR(50) DEFAULT 'Intermediate',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(student_id, skill_id)
);

-- ----------------------------------------------------------------------------
-- 8. ALUMNI SKILLS (Junction)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS alumni_skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    alumni_id UUID NOT NULL REFERENCES alumni_details(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    proficiency_level VARCHAR(50) DEFAULT 'Expert',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(alumni_id, skill_id)
);

-- ----------------------------------------------------------------------------
-- 9. MENTORSHIP REQUESTS TABLE (Feature 7)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mentorship_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    alumni_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    domain_id UUID REFERENCES domains(id) ON DELETE SET NULL,
    goals TEXT NOT NULL,
    message TEXT DEFAULT '',
    status VARCHAR(30) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected', 'completed')),
    meeting_details TEXT DEFAULT '',
    alumni_notes TEXT DEFAULT '',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 10. RESUME REQUESTS TABLE (Feature 8)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS resume_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    alumni_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    domain_id UUID REFERENCES domains(id) ON DELETE SET NULL,
    target_role VARCHAR(150) NOT NULL,
    request_notes TEXT DEFAULT '',
    resume_file_url TEXT NOT NULL,
    file_name VARCHAR(255) DEFAULT 'Resume.pdf',
    status VARCHAR(30) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected', 'under_review', 'feedback_provided', 'completed')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 11. RESUME FEEDBACK TABLE (Feature 8)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS resume_feedback (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resume_request_id UUID NOT NULL UNIQUE REFERENCES resume_requests(id) ON DELETE CASCADE,
    alumni_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    suggestions TEXT NOT NULL,
    recommendations TEXT DEFAULT '',
    interview_tips TEXT DEFAULT '',
    rating INT DEFAULT 5 CHECK (rating BETWEEN 1 AND 5),
    feedback_file_url TEXT DEFAULT '',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 12. WEBINARS TABLE (Feature 2)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS webinars (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    speaker_name VARCHAR(150) NOT NULL,
    speaker_designation VARCHAR(150) NOT NULL,
    speaker_company VARCHAR(150) NOT NULL,
    speaker_image_url TEXT DEFAULT '',
    webinar_date TIMESTAMPTZ NOT NULL,
    duration_minutes INT DEFAULT 60,
    meeting_link TEXT DEFAULT '',
    recording_url TEXT DEFAULT '',
    banner_url TEXT DEFAULT '',
    status VARCHAR(30) DEFAULT 'upcoming' CHECK (status IN ('upcoming', 'completed', 'cancelled')),
    created_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 13. WEBINAR REGISTRATIONS TABLE (Feature 2)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS webinar_registrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    webinar_id UUID NOT NULL REFERENCES webinars(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    registered_at TIMESTAMPTZ DEFAULT NOW(),
    attended BOOLEAN DEFAULT FALSE,
    UNIQUE(webinar_id, user_id)
);

-- ----------------------------------------------------------------------------
-- 14. JOBS AND INTERNSHIPS TABLE (Feature 3)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS jobs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    company_name VARCHAR(200) NOT NULL,
    company_logo_url TEXT DEFAULT '',
    job_type VARCHAR(50) NOT NULL CHECK (job_type IN ('full_time', 'internship', 'part_time', 'contract')),
    location VARCHAR(150) NOT NULL,
    is_remote BOOLEAN DEFAULT FALSE,
    description TEXT NOT NULL,
    requirements TEXT NOT NULL,
    required_skills TEXT DEFAULT '',
    salary_or_stipend VARCHAR(100) DEFAULT 'Best in Industry',
    application_deadline DATE,
    application_url TEXT DEFAULT '',
    posted_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    status VARCHAR(30) DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 15. INTERNSHIP / JOB APPLICATIONS TABLE (Feature 3)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS internship_applications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    resume_url TEXT NOT NULL,
    cover_note TEXT DEFAULT '',
    status VARCHAR(30) DEFAULT 'applied' CHECK (status IN ('applied', 'shortlisted', 'interviewing', 'offered', 'rejected')),
    applied_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(job_id, student_id)
);

-- ----------------------------------------------------------------------------
-- 16. WORKSHOPS AND BOOTCAMPS TABLE (Feature 4)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS workshops (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    trainer_name VARCHAR(150) NOT NULL,
    trainer_organization VARCHAR(150) NOT NULL,
    schedule_date TIMESTAMPTZ NOT NULL,
    duration_hours NUMERIC(3,1) DEFAULT 4.0,
    venue_or_link TEXT NOT NULL,
    materials_url TEXT DEFAULT '',
    max_participants INT DEFAULT 100,
    status VARCHAR(30) DEFAULT 'upcoming' CHECK (status IN ('upcoming', 'completed', 'cancelled')),
    created_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 17. WORKSHOP REGISTRATIONS TABLE (Feature 4)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS workshop_registrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workshop_id UUID NOT NULL REFERENCES workshops(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    registered_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(workshop_id, user_id)
);

-- ----------------------------------------------------------------------------
-- 18. SCHOLARSHIPS TABLE (Feature 5)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS scholarships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    provider_name VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    eligibility TEXT NOT NULL,
    amount_or_grant VARCHAR(150) NOT NULL,
    application_deadline DATE,
    official_link TEXT NOT NULL,
    category VARCHAR(100) DEFAULT 'Merit Based',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 19. CAREER ROADMAPS TABLE (Feature 6)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS career_roadmaps (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    domain_id UUID REFERENCES domains(id) ON DELETE SET NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    total_milestones INT DEFAULT 5,
    difficulty_level VARCHAR(50) DEFAULT 'Beginner to Advanced',
    estimated_months INT DEFAULT 6,
    icon VARCHAR(60) DEFAULT 'route',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 20. ROADMAP MILESTONES TABLE (Feature 6)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS roadmap_milestones (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    roadmap_id UUID NOT NULL REFERENCES career_roadmaps(id) ON DELETE CASCADE,
    step_order INT NOT NULL,
    milestone_title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    required_skills TEXT DEFAULT '',
    learning_resources TEXT DEFAULT '',
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 21. EXAM RESOURCES TABLE (Feature 9)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS exam_resources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    exam_type VARCHAR(50) NOT NULL CHECK (exam_type IN ('UPSC', 'SSC', 'TNPSC', 'GATE', 'StateGovt')),
    title VARCHAR(255) NOT NULL,
    category VARCHAR(50) NOT NULL CHECK (category IN ('study_plan', 'pyq', 'practice_test', 'notification', 'materials')),
    description TEXT DEFAULT '',
    file_url TEXT NOT NULL,
    year_or_session VARCHAR(50) DEFAULT '2026',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 22. DISCUSSION GROUPS TABLE (Feature 10)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS discussion_groups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    domain_id UUID REFERENCES domains(id) ON DELETE SET NULL,
    icon_url TEXT DEFAULT '',
    created_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    member_count INT DEFAULT 1,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 23. DISCUSSION MEMBERS TABLE (Feature 10)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS discussion_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID NOT NULL REFERENCES discussion_groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    role VARCHAR(30) DEFAULT 'member' CHECK (role IN ('member', 'moderator', 'admin')),
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(group_id, user_id)
);

-- ----------------------------------------------------------------------------
-- 24. DISCUSSION POSTS TABLE (Feature 10)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS discussion_posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID NOT NULL REFERENCES discussion_groups(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    attachment_url TEXT DEFAULT '',
    likes_count INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 25. DISCUSSION REPLIES TABLE (Feature 10)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS discussion_replies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES discussion_posts(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 26. STARTUP IDEAS TABLE (Feature 11)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS startup_ideas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    industry VARCHAR(150) NOT NULL,
    summary TEXT NOT NULL,
    problem_statement TEXT NOT NULL,
    solution TEXT NOT NULL,
    pitch_deck_url TEXT DEFAULT '',
    funding_stage VARCHAR(100) DEFAULT 'Idea Stage',
    looking_for_mentor BOOLEAN DEFAULT TRUE,
    likes_count INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 27. CAREER RESOURCES TABLE (Feature 12)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS career_resources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    resource_type VARCHAR(50) DEFAULT 'pdf' CHECK (resource_type IN ('pdf', 'doc', 'video', 'audio', 'link')),
    file_url TEXT NOT NULL,
    file_size VARCHAR(50) DEFAULT '2.4 MB',
    uploaded_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    download_count INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 28. EVENTS AND ANNOUNCEMENTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    event_type VARCHAR(50) DEFAULT 'announcement' CHECK (event_type IN ('announcement', 'meetup', 'career_fair', 'hackathon')),
    description TEXT NOT NULL,
    event_date TIMESTAMPTZ NOT NULL,
    location VARCHAR(200) NOT NULL,
    is_online BOOLEAN DEFAULT FALSE,
    meeting_or_venue_link TEXT DEFAULT '',
    banner_url TEXT DEFAULT '',
    created_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 29. EVENT REGISTRATIONS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS event_registrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    registered_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(event_id, user_id)
);

-- ----------------------------------------------------------------------------
-- 30. NOTIFICATIONS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    notification_type VARCHAR(50) DEFAULT 'system',
    reference_id UUID,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 31. ACHIEVEMENTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS achievements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    user_type VARCHAR(20) DEFAULT 'student' CHECK (user_type IN ('student', 'alumni')),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    achievement_date DATE DEFAULT CURRENT_DATE,
    certificate_url TEXT DEFAULT '',
    category VARCHAR(100) DEFAULT 'Academic / Competition',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 32. SUPPORT REQUESTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS support_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    category VARCHAR(100) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    attachment_url TEXT DEFAULT '',
    status VARCHAR(30) DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'resolved', 'closed')),
    admin_response TEXT DEFAULT '',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 33. FILE METADATA TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS file_metadata (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bucket_id VARCHAR(100) NOT NULL,
    file_path TEXT NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    file_size_bytes BIGINT DEFAULT 0,
    mime_type VARCHAR(100) DEFAULT 'application/octet-stream',
    uploaded_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 34. AUDIT LOGS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    admin_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    target_type VARCHAR(100) NOT NULL,
    target_id UUID,
    details JSONB DEFAULT '{}'::jsonb,
    ip_address VARCHAR(50) DEFAULT '127.0.0.1',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- INDEXES FOR HIGH PERFORMANCE
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_profiles_role ON profiles(role);
CREATE INDEX IF NOT EXISTS idx_profiles_department ON profiles(department_id);
CREATE INDEX IF NOT EXISTS idx_alumni_verification ON alumni_details(verification_status);
CREATE INDEX IF NOT EXISTS idx_alumni_domain ON alumni_details(professional_domain);
CREATE INDEX IF NOT EXISTS idx_mentorship_student ON mentorship_requests(student_id);
CREATE INDEX IF NOT EXISTS idx_mentorship_alumni ON mentorship_requests(alumni_id);
CREATE INDEX IF NOT EXISTS idx_mentorship_status ON mentorship_requests(status);
CREATE INDEX IF NOT EXISTS idx_resume_requests_student ON resume_requests(student_id);
CREATE INDEX IF NOT EXISTS idx_resume_requests_alumni ON resume_requests(alumni_id);
CREATE INDEX IF NOT EXISTS idx_resume_requests_status ON resume_requests(status);
CREATE INDEX IF NOT EXISTS idx_jobs_status ON jobs(status);
CREATE INDEX IF NOT EXISTS idx_webinars_status ON webinars(status);
CREATE INDEX IF NOT EXISTS idx_notifications_user_unread ON notifications(user_id, is_read);
CREATE INDEX IF NOT EXISTS idx_resources_category ON career_resources(category);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE student_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE alumni_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE mentorship_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE resume_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE resume_feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE support_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- Profiles: Public can read, user can update self, admin can all
CREATE POLICY "Public profiles are viewable by everyone" ON profiles FOR SELECT USING (true);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = auth_user_id);

-- Mentorship Requests: Students & assigned alumni can see their own
CREATE POLICY "Users can see own mentorship requests" ON mentorship_requests 
FOR SELECT USING (
    auth.uid() IN (
        SELECT auth_user_id FROM profiles WHERE id = mentorship_requests.student_id OR id = mentorship_requests.alumni_id
    ) OR EXISTS (
        SELECT 1 FROM profiles WHERE auth_user_id = auth.uid() AND role = 'admin'
    )
);

-- Resume Requests: Only student and assigned alumni
CREATE POLICY "Users can see own resume requests" ON resume_requests
FOR SELECT USING (
    auth.uid() IN (
        SELECT auth_user_id FROM profiles WHERE id = resume_requests.student_id OR id = resume_requests.alumni_id
    ) OR EXISTS (
        SELECT 1 FROM profiles WHERE auth_user_id = auth.uid() AND role = 'admin'
    )
);

-- Notifications: Only target user can read
CREATE POLICY "Users can read own notifications" ON notifications
FOR SELECT USING (
    auth.uid() IN (SELECT auth_user_id FROM profiles WHERE id = notifications.user_id)
);

-- ============================================================================
-- SUPABASE STORAGE BUCKETS SETUP
-- ============================================================================
INSERT INTO storage.buckets (id, name, public) VALUES
('profile-images', 'profile-images', true),
('resumes', 'resumes', false),
('webinar-videos', 'webinar-videos', true),
('audio-files', 'audio-files', true),
('career-documents', 'career-documents', true),
('learning-resources', 'learning-resources', true),
('workshop-materials', 'workshop-materials', true),
('certificates', 'certificates', true)
ON CONFLICT (id) DO NOTHING;
