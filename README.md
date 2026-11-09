# BRIDGE CLUB 2.0 – STUDENT ALUMNI PORTAL
### Government College of Engineering, Erode (GCE Erode)

A centralized digital platform connecting students, alumni, and college administrators for **Government College of Engineering, Erode (GCE Erode)**. The platform provides smart alumni matching, 1-on-1 mentorship, ATS resume reviews, job and internship opportunities, alumni webinars, workshops, career roadmaps, competitive exam preparation, startup pitches, and a centralized career resource library.

---

## 🚀 Key Technology Stack

- **Frontend**: Flutter (Dart), Material 3, Riverpod State Management, Responsive Web & Android/iOS.
- **Backend**: Python FastAPI, REST API Architecture, Pydantic, Uvicorn, Supabase Python Client.
- **Database**: Supabase PostgreSQL (34 Normalized Relational Tables with RLS & Foreign Keys).
- **Authentication**: Supabase Authentication with Role-Based Access Control (`student`, `alumni`, `admin`).
- **File Storage**: Supabase Storage (8 Dedicated Buckets).

---

## 🎨 UI/UX Design System

- **Primary Navy Blue**: `#173B70`
- **Dark Navy**: `#102C55`
- **Primary Blue**: `#1976D2`
- **Cyan Accent**: `#39C6D6`
- **Teal**: `#119B83`
- **Green**: `#23966A`
- **Background**: `#F5F8FC`
- **Pastel Card Backgrounds**:
  - Light Blue Card: `#E8F3FC`
  - Light Mint Card: `#E6F6F0`
  - Light Peach Card: `#FFF0E5`
  - Light Pink Card: `#FCEAF0`
  - Light Purple Card: `#F0ECFA`
- **Typography**: Inter Font Family with standardized hierarchy.

---

## 🌟 All 12 Mandatory Core Features

1. **Smart Student–Alumni Matching**:
   - Multi-criteria filtering by department (CSE, ECE, EEE, MECH, CIVIL, IT, AUTO), graduation year, company (Google, AWS, Microsoft, Nvidia, Zoho, Bosch), professional domain, and skills.
   - Profile view and 1-click connect requests.
2. **Webinars & Skill Sessions**:
   - Upcoming and completed webinars with speaker information.
   - Live student registration and video recording playback links.
3. **Jobs & Internship Opportunities**:
   - Curated opportunities with compensation, location, remote tags, and deadlines.
   - Direct application modal with student resume link and cover notes.
4. **Workshops & Bootcamps**:
   - Hands-on technical bootcamps with industry trainers and downloadable materials.
5. **Scholarships & Financial Support**:
   - Alumni Merit Grants, Tamil Nadu Government Fellowships, and Diversity Fellowships with official application links and bookmarking.
6. **Personalized Career Roadmaps**:
   - Tracks for Software Development, Data Engineering, AI/ML, and Cloud Computing.
   - Step-by-step milestone checklists with real-time percentage progress calculation.
7. **One-to-One Mentorship**:
   - Student goal submission and alumni request review queue.
   - Accept/Reject actions with Google Meet link generation and alumni notes.
8. **Resume & Interview Preparation**:
   - Student PDF resume upload and request submission.
   - Alumni review screen with 5-star rating, ATS suggestions, structure recommendations, and interview preparation strategies.
9. **Competitive & Government Exam Support**:
   - TNPSC Combined Engineering Services (CESE), UPSC Indian Engineering Services (IES), and SSC CGL preparation materials, study plans, and PYQs.
10. **Peer Learning & Group Discussions**:
    - Discussion groups (Competitive Programming, Cloud & DevOps, UPSC Study Circle).
    - Threaded replies, author badges, and upvotes.
11. **Startup & Innovation Support**:
    - Student venture pitches (AgriTech, IoT, AI).
    - Incubation support and alumni investor connect requests.
12. **Career Resource Library**:
    - 12 categories: Technical Interview Questions, Python, Java, SQL, DSA, Data Engineering, Cloud, Aptitude, Communication Skills, Resume Templates, Govt Exam, Study Materials.
    - File format indicators (PDF, DOC, Video) and download tracking.

---

## 👥 Three Independent Login Systems

1. **Student Login**:
   - Default Demo: `rahul.student@gceerode.ac.in` / `student123`
   - Access: Student Dashboard, Mentorship Requests, Resume Submission, Job Applications, Roadmaps.
2. **Alumni Login**:
   - Default Demo: `karthik.s@alumni.gceerode.ac.in` / `alumni123`
   - Access: Alumni Dashboard, Mentorship Queue, Resume Review Console, Job & Webinar Publishing.
3. **Admin Login**:
   - Default Demo: `admin@gceerode.ac.in` / `admin123`
   - Access: Institutional Admin Console, Alumni Verification Approval/Rejection, Metrics, Audit Logs.

*Note: For testing and evaluation, the top navigation bar also includes an instant 1-click Role Switcher pill (`[Student] [Alumni] [Admin]`).*

---

## 🗄️ Database Architecture (34 Tables)

The complete SQL migration and seed script is provided in `database/schema.sql` and `database/seed_data.sql`:
1. `profiles`
2. `departments`
3. `domains`
4. `skills`
5. `student_details`
6. `alumni_details`
7. `student_skills`
8. `alumni_skills`
9. `mentorship_requests`
10. `resume_requests`
11. `resume_feedback`
12. `webinars`
13. `webinar_registrations`
14. `jobs`
15. `internship_applications`
16. `workshops`
17. `workshop_registrations`
18. `scholarships`
19. `career_roadmaps`
20. `roadmap_milestones`
21. `exam_resources`
22. `discussion_groups`
23. `discussion_members`
24. `discussion_posts`
25. `discussion_replies`
26. `startup_ideas`
27. `career_resources`
28. `events`
29. `event_registrations`
30. `notifications`
31. `achievements`
32. `support_requests`
33. `file_metadata`
34. `audit_logs`

### Storage Buckets (8 Buckets)
- `profile-images`
- `resumes`
- `webinar-videos`
- `audio-files`
- `career-documents`
- `learning-resources`
- `workshop-materials`
- `certificates`

---

## 🚀 How to Run the Application

### 1. Start the FastAPI Backend
```bash
# In the project root:
python run_backend.py
```
Backend will start on `http://127.0.0.1:8000`. You can explore interactive Swagger documentation at `http://127.0.0.1:8000/docs`.

### 2. Run the Flutter Frontend
```bash
# Web application:
flutter run -d chrome

# Android mobile:
flutter run -d android

# Windows desktop:
flutter run -d windows
```

---

## 🛡️ Security & Role-Based Authorization
- Supabase JWT token verification on all protected FastAPI endpoints.
- Role dependency `require_role(["student"])`, `require_role(["alumni"])`, and `require_role(["admin"])`.
- Row-Level Security (RLS) policies defined for student private resumes, mentorship notes, and admin audit logs.
