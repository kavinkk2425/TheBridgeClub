import uuid
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from app.database import db
from app.auth import get_current_user

router = APIRouter(prefix="/scholarships", tags=["Feature 5: Scholarships & Financial Support"])

@router.get("/")
def get_scholarships(category: Optional[str] = None, search: Optional[str] = None):
    results = db.scholarships
    if category:
        results = [s for s in results if s.get("category") == category]
    if search:
        q = search.lower()
        results = [
            s for s in results if q in s["title"].lower() or q in s["provider_name"].lower() or q in s.get("description", "").lower()
        ]
    return results

@router.post("/{scholarship_id}/toggle-save")
def toggle_save_scholarship(scholarship_id: str, user: dict = Depends(get_current_user)):
    sch = next((s for s in db.scholarships if s["id"] == scholarship_id), None)
    if not sch:
        raise HTTPException(status_code=404, detail="Scholarship not found")
    
    current_state = sch.get("is_saved", False)
    sch["is_saved"] = not current_state
    return {"message": "Saved state updated", "is_saved": sch["is_saved"]}
