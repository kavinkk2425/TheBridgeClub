import uuid
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from app.database import db

router = APIRouter(prefix="/exams", tags=["Feature 9: Competitive & Government Exams"])

@router.get("/")
def get_exam_resources(
    exam_type: Optional[str] = None,
    category: Optional[str] = None,
    search: Optional[str] = None
):
    results = db.exam_resources
    if exam_type and exam_type != "ALL":
        results = [r for r in results if r["exam_type"].upper() == exam_type.upper()]
    if category and category != "ALL":
        results = [r for r in results if r["category"] == category]
    if search:
        q = search.lower()
        results = [
            r for r in results if q in r["title"].lower() or q in r.get("description", "").lower()
        ]
    return results

@router.post("/")
def create_exam_resource(payload: dict):
    new_res = {
        "id": str(uuid.uuid4()),
        "exam_type": payload.get("exam_type", "TNPSC"),
        "title": payload.get("title"),
        "category": payload.get("category", "study_plan"),
        "description": payload.get("description", ""),
        "file_url": payload.get("file_url", "https://storage.supabase.co/career-documents/exam_doc.pdf"),
        "year_or_session": payload.get("year_or_session", "2026")
    }
    db.exam_resources.insert(0, new_res)
    return new_res
