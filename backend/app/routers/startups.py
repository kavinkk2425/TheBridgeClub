import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user
from app.schemas import StartupCreateRequest

router = APIRouter(prefix="/startups", tags=["Feature 11: Startup & Innovation Support"])

@router.get("/")
def get_startup_ideas():
    return db.startup_ideas

@router.post("/")
def submit_startup_idea(payload: StartupCreateRequest, user: dict = Depends(get_current_user)):
    idea_id = str(uuid.uuid4())
    new_idea = {
        "id": idea_id,
        "student_id": user["id"],
        "author_name": user["full_name"],
        "title": payload.title,
        "industry": payload.industry,
        "summary": payload.summary,
        "problem_statement": payload.problem_statement,
        "solution": payload.solution,
        "funding_stage": payload.funding_stage,
        "looking_for_mentor": True,
        "likes_count": 1,
        "created_at": "2026-11-06T12:00:00Z"
    }
    db.startup_ideas.insert(0, new_idea)
    return new_idea

@router.post("/{idea_id}/upvote")
def upvote_idea(idea_id: str):
    idea = next((i for i in db.startup_ideas if i["id"] == idea_id), None)
    if not idea:
        raise HTTPException(status_code=404, detail="Startup idea not found")
    idea["likes_count"] = idea.get("likes_count", 0) + 1
    return {"likes_count": idea["likes_count"]}
