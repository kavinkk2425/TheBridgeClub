from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user

router = APIRouter(prefix="/roadmaps", tags=["Feature 6: Personalized Career Roadmaps"])

@router.get("/")
def get_roadmaps():
    enriched = []
    for rm in db.career_roadmaps:
        milestones = [m for m in db.roadmap_milestones if m["roadmap_id"] == rm["id"]]
        completed = sum(1 for m in milestones if m.get("is_completed", False))
        total = len(milestones) if milestones else 1
        pct = int((completed / total) * 100)
        enriched.append({
            **rm,
            "milestones": milestones,
            "progress_percentage": pct,
            "completed_milestones": completed,
            "total_milestones": len(milestones)
        })
    return enriched

@router.get("/{roadmap_id}")
def get_roadmap_details(roadmap_id: str):
    rm = next((r for r in db.career_roadmaps if r["id"] == roadmap_id), None)
    if not rm:
        raise HTTPException(status_code=404, detail="Roadmap not found")
    
    milestones = [m for m in db.roadmap_milestones if m["roadmap_id"] == roadmap_id]
    milestones.sort(key=lambda x: x["step_order"])
    completed = sum(1 for m in milestones if m.get("is_completed", False))
    total = len(milestones) if milestones else 1
    pct = int((completed / total) * 100)
    
    return {
        **rm,
        "milestones": milestones,
        "progress_percentage": pct,
        "completed_milestones": completed,
        "total_milestones": len(milestones)
    }

@router.post("/milestones/{milestone_id}/toggle")
def toggle_milestone(milestone_id: str, user: dict = Depends(get_current_user)):
    ms = next((m for m in db.roadmap_milestones if m["id"] == milestone_id), None)
    if not ms:
        raise HTTPException(status_code=404, detail="Milestone not found")
    
    ms["is_completed"] = not ms.get("is_completed", False)

    # Recalculate student overall roadmap progress
    all_ms = [m for m in db.roadmap_milestones if m["roadmap_id"] == ms["roadmap_id"]]
    done = sum(1 for m in all_ms if m.get("is_completed", False))
    pct = int((done / len(all_ms)) * 100) if all_ms else 0

    return {
        "message": "Milestone updated",
        "milestone_id": milestone_id,
        "is_completed": ms["is_completed"],
        "roadmap_progress": pct
    }
