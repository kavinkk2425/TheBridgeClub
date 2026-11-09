import uuid
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from app.database import db
from app.auth import get_current_user
from app.schemas import CareerResourceCreate

router = APIRouter(prefix="/resources", tags=["Feature 12: Career Resource Library"])

@router.get("/")
def get_career_resources(
    category: Optional[str] = None,
    resource_type: Optional[str] = None,
    search: Optional[str] = None
):
    results = db.career_resources
    if category and category != "All":
        results = [r for r in results if r["category"].lower() == category.lower()]
    if resource_type and resource_type != "all":
        results = [r for r in results if r.get("resource_type") == resource_type]
    if search:
        q = search.lower()
        results = [
            r for r in results if q in r["title"].lower() or q in r.get("description", "").lower() or q in r["category"].lower()
        ]
    return results

@router.post("/")
def create_resource(payload: CareerResourceCreate, user: dict = Depends(get_current_user)):
    res_id = str(uuid.uuid4())
    new_res = {
        "id": res_id,
        "category": payload.category,
        "title": payload.title,
        "description": payload.description,
        "resource_type": payload.resource_type,
        "file_url": payload.file_url,
        "file_size": payload.file_size,
        "download_count": 0,
        "created_at": "2026-11-06T12:00:00Z"
    }
    db.career_resources.insert(0, new_res)
    return new_res

@router.post("/{resource_id}/download-track")
def track_download(resource_id: str):
    res = next((r for r in db.career_resources if r["id"] == resource_id), None)
    if not res:
        raise HTTPException(status_code=404, detail="Resource not found")
    res["download_count"] = res.get("download_count", 0) + 1
    return {"message": "Download tracked", "download_count": res["download_count"]}
