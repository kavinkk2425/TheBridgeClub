-- ============================================================================
-- BRIDGE CLUB 2.0 – GCE ERODE SEED DATA
-- ============================================================================

-- 1. DEPARTMENTS
INSERT INTO departments (id, name, code, description) VALUES
('d1111111-1111-1111-1111-111111111111', 'Computer Science and Engineering', 'CSE', 'Department of CSE, GCE Erode'),
('d2222222-2222-2222-2222-222222222222', 'Electronics and Communication Engineering', 'ECE', 'Department of ECE, GCE Erode'),
('d3333333-3333-3333-3333-333333333333', 'Electrical and Electronics Engineering', 'EEE', 'Department of EEE, GCE Erode'),
('d4444444-4444-4444-4444-444444444444', 'Mechanical Engineering', 'MECH', 'Department of Mechanical Engineering, GCE Erode'),
('d5555555-5555-5555-5555-555555555555', 'Civil Engineering', 'CIVIL', 'Department of Civil Engineering, GCE Erode'),
('d6666666-6666-6666-6666-666666666666', 'Information Technology', 'IT', 'Department of IT, GCE Erode'),
('d7777777-7777-7777-7777-777777777777', 'Automobile Engineering', 'AUTO', 'Department of Automobile Engineering, GCE Erode')
ON CONFLICT (id) DO NOTHING;

-- 2. DOMAINS
INSERT INTO domains (id, name, description, icon) VALUES
('m1111111-1111-1111-1111-111111111111', 'Software Development', 'Full-stack, Mobile, and Web Engineering', 'code'),
('m2222222-2222-2222-2222-222222222222', 'Cloud Computing', 'AWS, Azure, GCP, DevOps and Infrastructure', 'cloud'),
('m3333333-3333-3333-3333-333333333333', 'Data Engineering', 'Big Data, Spark, Kafka, SQL and Pipelines', 'storage'),
('m4444444-4444-4444-4444-444444444444', 'AI & Machine Learning', 'Deep Learning, NLP, Computer Vision and LLMs', 'psychology'),
('m5555555-5555-5555-5555-555555555555', 'Cybersecurity', 'Network Security, Ethical Hacking and Infosec', 'security'),
('m6666666-6666-6666-6666-666666666666', 'VLSI & Embedded Systems', 'Hardware Design, IoT, Firmware and Microcontrollers', 'memory')
ON CONFLICT (id) DO NOTHING;

-- 3. SKILLS
INSERT INTO skills (id, name, category) VALUES
('s0111111-1111-1111-1111-111111111111', 'Python', 'Programming Language'),
('s0222222-2222-2222-2222-222222222222', 'Flutter & Dart', 'Mobile App Development'),
('s0333333-3333-3333-3333-333333333333', 'Java', 'Programming Language'),
('s0444444-4444-4444-4444-444444444444', 'SQL & PostgreSQL', 'Database'),
('s0555555-5555-5555-5555-555555555555', 'AWS Cloud', 'Cloud & DevOps'),
('s0666666-6666-6666-6666-666666666666', 'FastAPI & REST', 'Backend Framework'),
('s0777777-7777-7777-7777-777777777777', 'Machine Learning', 'Data Science'),
('s0888888-8888-8888-8888-888888888888', 'Docker & Kubernetes', 'DevOps'),
('s0999999-9999-9999-9999-999999999999', 'Data Structures & Algorithms', 'Core CS'),
('s1000000-0000-0000-0000-000000000000', 'React & TypeScript', 'Frontend')
ON CONFLICT (id) DO NOTHING;

-- 4. PROFILES (Admin, Students, Alumni)
INSERT INTO profiles (id, email, full_name, role, avatar_url, phone, bio, department_id) VALUES
-- Admin
('a0000000-0000-0000-0000-000000000001', 'admin@gceerode.ac.in', 'Dr. S. Sundararajan', 'admin', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150', '+91 94431 00001', 'Dean & Chief Administrator, Alumni Relations, GCE Erode', 'd1111111-1111-1111-1111-111111111111'),

-- Alumni 1 (Verified - Google)
('b0000000-0000-0000-0000-000000000001', 'karthik.s@alumni.gceerode.ac.in', 'Karthik Subburaj', 'alumni', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150', '+91 98401 11223', 'Staff Software Engineer at Google | Batch of 2017 CSE | Passionate about mentoring GCE juniors.', 'd1111111-1111-1111-1111-111111111111'),

-- Alumni 2 (Verified - AWS)
('b0000000-0000-0000-0000-000000000002', 'priya.raman@alumni.gceerode.ac.in', 'Priya Ramanathan', 'alumni', 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=150', '+91 98402 33445', 'Senior Cloud Solutions Architect at Amazon Web Services (AWS) | Batch of 2018 ECE.', 'd2222222-2222-2222-2222-222222222222'),

-- Alumni 3 (Verified - Microsoft Data)
('b0000000-0000-0000-0000-000000000003', 'aravind.kumar@alumni.gceerode.ac.in', 'Aravind Kumar', 'alumni', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150', '+91 98403 55667', 'Lead Data Engineer at Microsoft | Batch of 2016 CSE | Specializes in Azure Synapse & Big Data.', 'd1111111-1111-1111-1111-111111111111'),

-- Alumni 4 (Verified - Nvidia AI)
('b0000000-0000-0000-0000-000000000004', 'ananya.s@alumni.gceerode.ac.in', 'Ananya Sridharan', 'alumni', 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=150', '+91 98404 77889', 'AI Research Scientist at Nvidia | Batch of 2019 ECE | Computer Vision and Deep Learning.', 'd2222222-2222-2222-2222-222222222222'),

-- Alumni 5 (Pending Verification)
('b0000000-0000-0000-0000-000000000005', 'rajesh.mech@alumni.gceerode.ac.in', 'Rajesh Kanna', 'alumni', 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150', '+91 98405 99001', 'Automotive Systems Specialist at Bosch India | Batch of 2021 MECH.', 'd4444444-4444-4444-4444-444444444444'),

-- Student 1 (Current user - Rahul)
('c0000000-0000-0000-0000-000000000001', 'rahul.student@gceerode.ac.in', 'Rahul Kannan', 'student', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150', '+91 97911 22334', 'Final Year CSE Student at GCE Erode. Enthusiastic about Full-Stack, Flutter and Cloud.', 'd1111111-1111-1111-1111-111111111111'),

-- Student 2 (Meera)
('c0000000-0000-0000-0000-000000000002', 'meera.student@gceerode.ac.in', 'Meera Sivakumar', 'student', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150', '+91 97911 44556', 'Third Year ECE Student. Interested in IoT, AI and Embedded Hardware.', 'd2222222-2222-2222-2222-222222222222')
ON CONFLICT (id) DO NOTHING;

-- 5. STUDENT DETAILS
INSERT INTO student_details (id, profile_id, register_number, degree, batch_year, current_semester, cgpa, linkedin_url, github_url, resume_url, career_interest, profile_completion) VALUES
('st111111-1111-1111-1111-111111111111', 'c0000000-0000-0000-0000-000000000001', '730421104045', 'B.E. Computer Science and Engineering', '2023 - 2027', 6, 8.85, 'https://linkedin.com/in/rahul-kannan-gce', 'https://github.com/rahulkannan', 'https://storage.supabase.co/resumes/rahul_resume.pdf', 'Software Development & Cloud Engineering', 85),
('st222222-2222-2222-2222-222222222222', 'c0000000-0000-0000-0000-000000000002', '730422106032', 'B.E. Electronics and Communication', '2024 - 2028', 4, 9.10, 'https://linkedin.com/in/meera-siva-gce', 'https://github.com/meerasiva', 'https://storage.supabase.co/resumes/meera_resume.pdf', 'AI/ML & Embedded Systems', 70)
ON CONFLICT (id) DO NOTHING;

-- 6. ALUMNI DETAILS
INSERT INTO alumni_details (id, profile_id, graduation_year, degree, current_company, designation, work_location, professional_domain, domain_id, years_of_experience, linkedin_url, verification_status, is_mentor_available) VALUES
('al111111-1111-1111-1111-111111111111', 'b0000000-0000-0000-0000-000000000001', 2017, 'B.E. CSE', 'Google', 'Staff Software Engineer', 'Bengaluru, India', 'Software Development', 'm1111111-1111-1111-1111-111111111111', 8.5, 'https://linkedin.com/in/karthiksubburaj', 'verified', TRUE),
('al222222-2222-2222-2222-222222222222', 'b0000000-0000-0000-0000-000000000002', 2018, 'B.E. ECE', 'Amazon Web Services', 'Senior Cloud Architect', 'Hyderabad, India', 'Cloud Computing', 'm2222222-2222-2222-2222-222222222222', 7.0, 'https://linkedin.com/in/priyaramanathan', 'verified', TRUE),
('al333333-3333-3333-3333-333333333333', 'b0000000-0000-0000-0000-000000000003', 2016, 'B.E. CSE', 'Microsoft', 'Lead Data Engineer', 'Bengaluru, India', 'Data Engineering', 'm3333333-3333-3333-3333-333333333333', 9.0, 'https://linkedin.com/in/aravindkumar-data', 'verified', TRUE),
('al444444-4444-4444-4444-444444444444', 'b0000000-0000-0000-0000-000000000004', 2019, 'B.E. ECE', 'Nvidia', 'AI Research Scientist', 'Bengaluru, India', 'AI & Machine Learning', 'm4444444-4444-4444-4444-444444444444', 6.0, 'https://linkedin.com/in/ananyasridhar', 'verified', TRUE),
('al555555-5555-5555-5555-555555555555', 'b0000000-0000-0000-0000-000000000005', 2021, 'B.E. MECH', 'Bosch India', 'Automotive Systems Specialist', 'Coimbatore, India', 'Embedded & Automotive', 'm6666666-6666-6666-6666-666666666666', 4.0, 'https://linkedin.com/in/rajeshkanna-bosch', 'pending', FALSE)
ON CONFLICT (id) DO NOTHING;

-- 7. WEBINARS (Feature 2)
INSERT INTO webinars (id, title, description, speaker_name, speaker_designation, speaker_company, speaker_image_url, webinar_date, duration_minutes, meeting_link, recording_url, status, created_by) VALUES
('w1111111-1111-1111-1111-111111111111', 'Cracking FAANG Software Engineering Interviews', 'Comprehensive session by Google Staff Engineer on DSA patterns, system design, and behavioral rounds.', 'Karthik Subburaj', 'Staff Software Engineer', 'Google', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150', NOW() + INTERVAL '3 days', 90, 'https://meet.google.com/gce-faang-prep', '', 'upcoming', 'b0000000-0000-0000-0000-000000000001'),
('w2222222-2222-2222-2222-222222222222', 'Building Scalable Serverless Architectures on AWS', 'Learn AWS Lambda, DynamoDB, API Gateway and Terraform with real enterprise case studies.', 'Priya Ramanathan', 'Senior Cloud Architect', 'Amazon Web Services', 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=150', NOW() + INTERVAL '7 days', 75, 'https://meet.google.com/aws-gce-cloud', '', 'upcoming', 'b0000000-0000-0000-0000-000000000002'),
('w3333333-3333-3333-3333-333333333333', 'Modern Big Data Engineering with Spark & Kafka', 'Recorded session on building real-time data streaming pipelines and lakehouses.', 'Aravind Kumar', 'Lead Data Engineer', 'Microsoft', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150', NOW() - INTERVAL '10 days', 90, '', 'https://storage.supabase.co/webinar-videos/spark_kafka_gce.mp4', 'completed', 'b0000000-0000-0000-0000-000000000003')
ON CONFLICT (id) DO NOTHING;

-- 8. JOBS & INTERNSHIPS (Feature 3)
INSERT INTO jobs (id, title, company_name, job_type, location, is_remote, description, requirements, required_skills, salary_or_stipend, application_deadline, application_url, posted_by, status) VALUES
('j1111111-1111-1111-1111-111111111111', 'Software Development Intern (Summer 2026)', 'Zoho Corporation', 'internship', 'Chennai, Tamil Nadu', FALSE, 'Looking for enthusiastic problem solvers to build scalable web modules and internal developer tools.', 'Open to 3rd and 4th year B.E. students. Strong DSA and problem-solving skills.', 'Java, Python, C++, Data Structures', '₹35,000 / month', CURRENT_DATE + 30, 'https://careers.zoho.com/apply', 'b0000000-0000-0000-0000-000000000001', 'open'),
('j2222222-2222-2222-2222-222222222222', 'Graduate Cloud Support Engineer', 'Amazon Web Services', 'full_time', 'Bengaluru, Karnataka', TRUE, 'Support enterprise clients running production infrastructure on AWS cloud services.', 'Graduating batch of 2026/2027. Familiarity with Linux, Networking and Cloud fundamentals.', 'AWS, Linux, Networking, Python', '₹14,50,000 LPA', CURRENT_DATE + 45, 'https://amazon.jobs/aws-grad-2026', 'b0000000-0000-0000-0000-000000000002', 'open'),
('j3333333-3333-3333-3333-333333333333', 'Data Engineering Trainee', 'Microsoft IDC', 'full_time', 'Hyderabad / Bengaluru', FALSE, 'Work with Azure Synapse, Databricks and PySpark to modernize data pipelines.', 'Strong SQL and Python skills. Good grasp of relational and distributed databases.', 'Python, SQL, Apache Spark, Azure', '₹18,00,000 LPA', CURRENT_DATE + 20, 'https://careers.microsoft.com', 'b0000000-0000-0000-0000-000000000003', 'open')
ON CONFLICT (id) DO NOTHING;

-- 9. WORKSHOPS & BOOTCAMPS (Feature 4)
INSERT INTO workshops (id, title, description, trainer_name, trainer_organization, schedule_date, duration_hours, venue_or_link, materials_url, max_participants, status, created_by) VALUES
('wk111111-1111-1111-1111-111111111111', 'Hands-on Production Flutter App Bootcamp', 'Intensive 2-day workshop building full-stack Flutter apps with Riverpod and FastAPI backend.', 'Karthik Subburaj & Alumni Tech Team', 'GCE Erode Coding Club', NOW() + INTERVAL '5 days', 8.0, 'GCE Erode Main Seminar Hall / Online Stream', 'https://storage.supabase.co/workshop-materials/flutter_bootcamp_slides.pdf', 120, 'upcoming', 'b0000000-0000-0000-0000-000000000001'),
('wk222222-2222-2222-2222-222222222222', 'AWS Cloud Practitioner & Architect Immersion', 'Interactive labs covering VPC, EC2, S3, IAM, and infrastructure best practices.', 'Priya Ramanathan', 'AWS Community Builders', NOW() + INTERVAL '12 days', 6.0, 'ECE Department Audio Visual Lab', 'https://storage.supabase.co/workshop-materials/aws_lab_guide.pdf', 80, 'upcoming', 'b0000000-0000-0000-0000-000000000002')
ON CONFLICT (id) DO NOTHING;

-- 10. SCHOLARSHIPS (Feature 5)
INSERT INTO scholarships (id, title, provider_name, description, eligibility, amount_or_grant, application_deadline, official_link, category) VALUES
('sc111111-1111-1111-1111-111111111111', 'GCE Erode Alumni Excellence Scholarship', 'GCE Alumni Association Trust', 'Annual merit scholarship awarding top performing engineering students across all 7 departments.', 'CGPA > 8.5, family income criteria applicable, active participation in college clubs.', '₹50,000 per student / year', CURRENT_DATE + 40, 'https://alumni.gceerode.ac.in/scholarships/apply', 'Alumni Merit Grant'),
('sc222222-2222-2222-2222-222222222222', 'Tamil Nadu Post-Matric Engineering Fellowship', 'Government of Tamil Nadu', 'State scholarship supporting meritorious backward and rural government engineering students.', 'Enrolled in full-time B.E. at government colleges in Tamil Nadu.', 'Full Tuition & Hostel Grant', CURRENT_DATE + 60, 'https://tnscholarships.gov.in', 'Government Welfare'),
('sc333333-3333-3333-3333-333333333333', 'Google Women in Tech Fellowship 2026', 'Google APAC', 'Global mentorship and financial grant aimed at empowering female undergraduate engineers.', 'Female students in 2nd or 3rd year engineering with strong CS fundamentals.', '₹1,50,000 + Google Mentorship', CURRENT_DATE + 25, 'https://buildyourfuture.withgoogle.com', 'Diversity & Innovation')
ON CONFLICT (id) DO NOTHING;

-- 11. CAREER ROADMAPS & MILESTONES (Feature 6)
INSERT INTO career_roadmaps (id, domain_id, title, description, total_milestones, difficulty_level, estimated_months, icon) VALUES
('rm111111-1111-1111-1111-111111111111', 'm1111111-1111-1111-1111-111111111111', 'Full-Stack Software Engineer Roadmap', 'Master frontend, backend APIs, SQL/NoSQL databases, and cloud deployment from ground up.', 5, 'Beginner to Advanced', 6, 'code'),
('rm222222-2222-2222-2222-222222222222', 'm3333333-3333-3333-3333-333333333333', 'Data Engineer & Big Data Specialist', 'Comprehensive pipeline from Python/SQL to Apache Spark, Kafka, Snowflake, and DBT.', 5, 'Intermediate to Advanced', 7, 'storage'),
('rm333333-3333-3333-3333-333333333333', 'm4444444-4444-4444-4444-444444444444', 'AI / ML & Deep Learning Engineer', 'Math fundamentals, Scikit-learn, PyTorch, Large Language Models, and MLOps deployment.', 5, 'Intermediate to Advanced', 8, 'psychology')
ON CONFLICT (id) DO NOTHING;

INSERT INTO roadmap_milestones (id, roadmap_id, step_order, milestone_title, description, required_skills, learning_resources, is_completed) VALUES
('ms111111-1111-1111-1111-111111111111', 'rm111111-1111-1111-1111-111111111111', 1, 'Core CS & Data Structures', 'Arrays, Linked Lists, Trees, Graphs, Sorting and Dynamic Programming.', 'DSA, Complexity Analysis', 'LeetCode Curated 75, NeetCode Roadmap', TRUE),
('ms222222-2222-2222-2222-222222222222', 'rm111111-1111-1111-1111-111111111111', 2, 'Backend Engineering & REST APIs', 'FastAPI/Node.js, PostgreSQL relational design, authentication and indexing.', 'FastAPI, PostgreSQL, JWT', 'FastAPI Official Docs, PostgreSQL Tutorial', TRUE),
('ms333333-3333-3333-3333-333333333333', 'rm111111-1111-1111-1111-111111111111', 3, 'Modern Mobile & Web Frontend', 'Flutter responsive architecture, Riverpod state management, Material 3 UI.', 'Flutter, Dart, Riverpod', 'Flutter Official Codelabs', FALSE),
('ms444444-4444-4444-4444-444444444444', 'rm111111-1111-1111-1111-111111111111', 4, 'Cloud Deployment & CI/CD', 'Docker containers, GitHub Actions, AWS EC2 and Supabase backend services.', 'Docker, AWS, CI/CD', 'Docker Getting Started Guide', FALSE),
('ms555555-5555-5555-5555-555555555555', 'rm111111-1111-1111-1111-111111111111', 5, 'System Design & Mock Interviews', 'Scalability, Load Balancing, Caching (Redis), CAP Theorem, and interview mock rounds.', 'High Level Design, Microservices', 'Designing Data-Intensive Applications', FALSE)
ON CONFLICT (id) DO NOTHING;

-- 12. MENTORSHIP & RESUME SAMPLES (Features 7 & 8)
INSERT INTO mentorship_requests (id, student_id, alumni_id, domain_id, goals, message, status, meeting_details, alumni_notes) VALUES
('mr111111-1111-1111-1111-111111111111', 'c0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'm1111111-1111-1111-1111-111111111111', 'Targeting Google and Product Companies for campus placements.', 'Hello Karthik anna, I would appreciate guidance on DSA preparation and structuring my projects for senior software engineer reviews.', 'accepted', 'Google Meet: https://meet.google.com/xyz-mentor-call on Saturday 5:00 PM', 'Reviewed initial background. Let us review the top 50 LeetCode patterns together.')
ON CONFLICT (id) DO NOTHING;

INSERT INTO resume_requests (id, student_id, alumni_id, domain_id, target_role, request_notes, resume_file_url, file_name, status) VALUES
('rr111111-1111-1111-1111-111111111111', 'c0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'm1111111-1111-1111-1111-111111111111', 'Associate Software Engineer', 'Please review my resume formatting, project bullet points and ATS score.', 'https://storage.supabase.co/resumes/rahul_resume_v2.pdf', 'Rahul_Kannan_SDE_Resume.pdf', 'feedback_provided')
ON CONFLICT (id) DO NOTHING;

INSERT INTO resume_feedback (id, resume_request_id, alumni_id, suggestions, recommendations, interview_tips, rating) VALUES
('rf111111-1111-1111-1111-111111111111', 'rr111111-1111-1111-1111-111111111111', 'b0000000-0000-0000-0000-000000000001', 'Strong technical foundation. Emphasize quantifiable metrics in your project descriptions (e.g. reduced latency by 35%, served 1000+ users).', 'Reorder your skills section: place Languages & Frameworks first, followed by Cloud & Databases. Keep formatting single-column ATS friendly.', 'Practice thinking out loud during system design rounds. For DSA, always state the brute-force time complexity first before giving optimal O(N) solution.', 5)
ON CONFLICT (id) DO NOTHING;

-- 13. COMPETITIVE & GOVT EXAM SUPPORT (Feature 9)
INSERT INTO exam_resources (id, exam_type, title, category, description, file_url, year_or_session) VALUES
('ex111111-1111-1111-1111-111111111111', 'TNPSC', 'TNPSC Combined Engineering Services (CESE) - Complete Syllabus & Strategy', 'study_plan', 'Detailed breakdown of Paper 1 (Civil/Mech/EEE/ECE) and Paper 2 (General Studies).', 'https://storage.supabase.co/career-documents/tnpsc_cese_guide.pdf', '2026'),
('ex222222-2222-2222-2222-222222222222', 'TNPSC', 'TNPSC Group 1 & 2 Preliminary Solved Question Papers (2020-2025)', 'pyq', 'Compilation of previous 5 years question papers with bilingual solutions (Tamil & English).', 'https://storage.supabase.co/career-documents/tnpsc_pyq_solved.pdf', '2025'),
('ex333333-3333-3333-3333-333333333333', 'UPSC', 'UPSC Indian Engineering Services (IES/ESE) Preparation Roadmap', 'study_plan', 'Technical engineering masterclass by GCE Erode alumni who cleared ESE.', 'https://storage.supabase.co/career-documents/upsc_ies_roadmap.pdf', '2026'),
('ex444444-4444-4444-4444-444444444444', 'SSC', 'SSC CGL General Intelligence & Quantitative Aptitude Practice Sets', 'practice_test', '10 full-length timed mock tests with detailed answer keys.', 'https://storage.supabase.co/career-documents/ssc_cgl_quant_mock.pdf', '2026')
ON CONFLICT (id) DO NOTHING;

-- 14. PEER LEARNING & DISCUSSION GROUPS (Feature 10)
INSERT INTO discussion_groups (id, name, description, domain_id, created_by, member_count) VALUES
('dg111111-1111-1111-1111-111111111111', 'Competitive Programming & DSA Club', 'Daily LeetCode discussions, weekly contest solutions, and algorithms deep dives.', 'm1111111-1111-1111-1111-111111111111', 'b0000000-0000-0000-0000-000000000001', 142),
('dg222222-2222-2222-2222-222222222222', 'Cloud & DevOps Builders', 'Discussing Docker, Kubernetes, AWS architectures, CI/CD pipelines and certifications.', 'm2222222-2222-2222-2222-222222222222', 'b0000000-0000-0000-0000-000000000002', 88),
('dg333333-3333-3333-3333-333333333333', 'GCE Erode UPSC & TNPSC Study Circle', 'Peer group sharing daily current affairs, government gazette notifications, and mock tests.', NULL, 'a0000000-0000-0000-0000-000000000001', 95)
ON CONFLICT (id) DO NOTHING;

INSERT INTO discussion_posts (id, group_id, author_id, title, content, likes_count) VALUES
('dp111111-1111-1111-1111-111111111111', 'dg111111-1111-1111-1111-111111111111', 'c0000000-0000-0000-0000-000000000001', 'How to tackle Dynamic Programming on Trees?', 'I have been practicing LeetCode hard problems on trees with DP. What is the standard mental model for subproblem memoization on tree nodes?', 14)
ON CONFLICT (id) DO NOTHING;

INSERT INTO discussion_replies (id, post_id, author_id, content) VALUES
('dr111111-1111-1111-1111-111111111111', 'dp111111-1111-1111-1111-111111111111', 'b0000000-0000-0000-0000-000000000001', 'Always think of Post-order traversal (DFS). Compute the results of the left and right children first, then combine them to form the current node state. Check out Problem 124 (Binary Tree Maximum Path Sum) as the canonical example!')
ON CONFLICT (id) DO NOTHING;

-- 15. STARTUP & INNOVATION SUPPORT (Feature 11)
INSERT INTO startup_ideas (id, student_id, title, industry, summary, problem_statement, solution, funding_stage, looking_for_mentor, likes_count) VALUES
('su111111-1111-1111-1111-111111111111', 'c0000000-0000-0000-0000-000000000001', 'AgriSense: IoT Smart Irrigation for Erode Turmeric Farmers', 'AgriTech & IoT', 'Automated soil moisture sensing and solar pump valve control using low-cost ESP32 microcontrollers.', 'Turmeric farmers in Erode district face severe water scarcity and uneven drip flow, leading to 25% yield loss.', 'IoT telemetry nodes sending moisture & soil pH data to a mobile dashboard that automatically opens irrigation valves.', 'Prototype Stage', TRUE, 38)
ON CONFLICT (id) DO NOTHING;

-- 16. CAREER RESOURCE LIBRARY (Feature 12)
INSERT INTO career_resources (id, category, title, description, resource_type, file_url, file_size, download_count) VALUES
('cr011111-1111-1111-1111-111111111111', 'Technical Interview Questions', 'Top 100 SDE Interview Coding Questions with Explanations', 'Curated DSA problems frequently asked in Amazon, Zoho, Cisco and Google interviews.', 'pdf', 'https://storage.supabase.co/learning-resources/top_100_sde.pdf', '3.8 MB', 240),
('cr022222-2222-2222-2222-222222222222', 'Python', 'Python for Production & FastAPI Handbook', 'Clean code best practices, async/await, Pydantic, SQLAlchemy and typing in Python.', 'pdf', 'https://storage.supabase.co/learning-resources/python_fastapi_guide.pdf', '2.1 MB', 195),
('cr033333-3333-3333-3333-333333333333', 'SQL', 'The Ultimate PostgreSQL Query Optimization & Indexing Guide', 'Deep dive into EXPLAIN ANALYZE, B-Tree vs GIN indexes, partitioning and query tuning.', 'pdf', 'https://storage.supabase.co/learning-resources/postgres_mastery.pdf', '1.9 MB', 310),
('cr044444-4444-4444-4444-444444444444', 'Data Structures and Algorithms', 'Visual Algorithms and Graph Theory Cheatsheet', 'BFS, DFS, Dijkstra, Bellman-Ford, Kruskals, Floyd-Warshall with clear diagrams.', 'pdf', 'https://storage.supabase.co/learning-resources/dsa_cheatsheet.pdf', '4.2 MB', 450),
('cr055555-5555-5555-5555-555555555555', 'Cloud Computing', 'AWS Certified Solutions Architect Associate Study Notes', 'Comprehensive notes covering VPC, S3, IAM, CloudFront, Route53, ECS and RDS.', 'pdf', 'https://storage.supabase.co/learning-resources/aws_saa_notes.pdf', '5.1 MB', 180),
('cr066666-6666-6666-6666-666666666666', 'Resume Templates', 'Single-Column Harvard & Tech ATS Resume Template', 'Clean LaTeX and Word resume template proven to pass 99% of Applicant Tracking Systems.', 'doc', 'https://storage.supabase.co/learning-resources/ats_resume_template.docx', '0.4 MB', 620),
('cr077777-7777-7777-7777-777777777777', 'Aptitude', 'Quantitative Aptitude & Logical Reasoning Master Formulae', 'Shortcuts for speed math, percentages, time and work, permutation & combination.', 'pdf', 'https://storage.supabase.co/learning-resources/quant_aptitude.pdf', '2.6 MB', 380),
('cr088888-8888-8888-8888-888888888888', 'Communication Skills', 'Professional Email Writing & Corporate Etiquette for Freshers', 'Templates for reach-outs, cold emailing alumni, interview follow-ups and offer negotiations.', 'pdf', 'https://storage.supabase.co/learning-resources/corporate_communication.pdf', '1.2 MB', 210)
ON CONFLICT (id) DO NOTHING;

-- 17. EVENTS & ANNOUNCEMENTS
INSERT INTO events (id, title, event_type, description, event_date, location, is_online, meeting_or_venue_link) VALUES
('ev111111-1111-1111-1111-111111111111', 'GCE Erode Annual Global Alumni Reunion 2026', 'meetup', 'Annual gathering of all alumni batches to inaugurate the Bridge Club 2.0 innovation lab.', NOW() + INTERVAL '14 days', 'GCE Erode College Auditorium', FALSE, 'https://alumni.gceerode.ac.in/reunion2026'),
('ev222222-2222-2222-2222-222222222222', 'Campus Placement Drive: Zoho & Cognizant Phase-1', 'career_fair', 'Placement registrations open for 2027 graduating batch. Coding round dates announced.', NOW() + INTERVAL '8 days', 'Auditorium & Computer Lab 1', FALSE, 'https://placement.gceerode.ac.in/apply')
ON CONFLICT (id) DO NOTHING;

-- 18. ACHIEVEMENTS
INSERT INTO achievements (id, user_id, user_type, title, description, achievement_date, category) VALUES
('ac111111-1111-1111-1111-111111111111', 'c0000000-0000-0000-0000-000000000001', 'student', '1st Prize - Smart India Hackathon 2025', 'Built an AI telemetry dispatch system for emergency municipal response in smart cities.', CURRENT_DATE - 45, 'National Hackathon'),
('ac222222-2222-2222-2222-222222222222', 'b0000000-0000-0000-0000-000000000001', 'alumni', 'Google Engineering Excellence Award 2025', 'Awarded for leading the migration of core indexing pipeline to distributed streaming.', CURRENT_DATE - 90, 'Corporate Recognition')
ON CONFLICT (id) DO NOTHING;

-- 19. SUPPORT REQUESTS
INSERT INTO support_requests (id, student_id, category, subject, description, status, admin_response) VALUES
('sr111111-1111-1111-1111-111111111111', 'c0000000-0000-0000-0000-000000000001', 'Mentorship Query', 'Request for Mock Interview in Cloud Architecture', 'I have an upcoming interview with AWS next month. Could an alumni mentor arrange a 45-minute technical system design mock?', 'resolved', 'Assigned mentor Priya Ramanathan (AWS Senior Cloud Architect). Please check your mentorship tab for meeting link.')
ON CONFLICT (id) DO NOTHING;

-- 20. NOTIFICATIONS
INSERT INTO notifications (id, user_id, title, message, notification_type, is_read) VALUES
('nt111111-1111-1111-1111-111111111111', 'c0000000-0000-0000-0000-000000000001', 'Mentorship Accepted!', 'Karthik Subburaj (Google) accepted your mentorship request. Check details in Mentorship tab.', 'mentorship', FALSE),
('nt222222-2222-2222-2222-222222222222', 'c0000000-0000-0000-0000-000000000001', 'Resume Feedback Received', 'Alumni feedback has been published on your resume request for Associate SDE.', 'resume', FALSE),
('nt333333-3333-3333-3333-333333333333', 'c0000000-0000-0000-0000-000000000001', 'New Internship Alert', 'Zoho Corporation posted Summer 2026 Software Development Internship.', 'job', TRUE)
ON CONFLICT (id) DO NOTHING;
