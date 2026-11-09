from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.routers import (
    auth,
    alumni_matching,
    webinars,
    jobs,
    workshops,
    scholarships,
    roadmaps,
    mentorship,
    resume,
    government_exams,
    discussions,
    startups,
    resources,
    events,
    achievements,
    support,
    notifications,
    admin,
    storage
)

app = FastAPI(
    title=f"{settings.PROJECT_NAME} API",
    description=f"Centralized Digital Platform connecting students, alumni, and administrators for {settings.INSTITUTION}",
    version="2.0.0"
)

# Cross-Origin Resource Sharing (CORS) for Flutter Web and Mobile
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register All Core and Supporting Feature Routers
app.include_router(auth.router, prefix="/api")
app.include_router(alumni_matching.router, prefix="/api")
app.include_router(webinars.router, prefix="/api")
app.include_router(jobs.router, prefix="/api")
app.include_router(workshops.router, prefix="/api")
app.include_router(scholarships.router, prefix="/api")
app.include_router(roadmaps.router, prefix="/api")
app.include_router(mentorship.router, prefix="/api")
app.include_router(resume.router, prefix="/api")
app.include_router(government_exams.router, prefix="/api")
app.include_router(discussions.router, prefix="/api")
app.include_router(startups.router, prefix="/api")
app.include_router(resources.router, prefix="/api")
app.include_router(events.router, prefix="/api")
app.include_router(achievements.router, prefix="/api")
app.include_router(support.router, prefix="/api")
app.include_router(notifications.router, prefix="/api")
app.include_router(admin.router, prefix="/api")
app.include_router(storage.router, prefix="/api")

@app.get("/")
def root():
    return {
        "status": "online",
        "app": settings.PROJECT_NAME,
        "institution": settings.INSTITUTION,
        "version": "2.0.0",
        "docs_url": "/docs"
    }

@app.get("/health")
def health():
    return {"status": "healthy", "service": "FastAPI Backend"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app.main:app", host=settings.HOST, port=settings.PORT, reload=True)
