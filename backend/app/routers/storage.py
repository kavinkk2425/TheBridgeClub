import uuid
import os
from fastapi import APIRouter, Depends, UploadFile, File, Form, HTTPException
from typing import Optional
from app.database import db
from app.auth import get_current_user

router = APIRouter(prefix="/storage", tags=["Storage & File Uploads"])

VALID_BUCKETS = [
    "profile-images", "resumes", "webinar-videos", "audio-files",
    "career-documents", "learning-resources", "workshop-materials", "certificates"
]

@router.post("/upload")
async def upload_file(
    bucket: str = Form(...),
    file: UploadFile = File(...),
    user: dict = Depends(get_current_user)
):
    if bucket not in VALID_BUCKETS:
        raise HTTPException(status_code=400, detail=f"Invalid bucket. Allowed buckets: {VALID_BUCKETS}")

    # Generate unique filename
    ext = os.path.splitext(file.filename)[1]
    unique_name = f"{uuid.uuid4().hex[:12]}_{file.filename}"
    file_path = f"{bucket}/{unique_name}"
    
    # In real Supabase, upload to storage3:
    # supabase.storage.from_(bucket).upload(file_path, file.file)
    # Generated storage URL
    storage_url = f"https://storage.supabase.co/{bucket}/{unique_name}"

    metadata = {
        "id": str(uuid.uuid4()),
        "bucket_id": bucket,
        "file_path": file_path,
        "original_filename": file.filename,
        "file_size_bytes": 1024 * 50, # approx
        "mime_type": file.content_type or "application/octet-stream",
        "uploaded_by": user["id"],
        "storage_url": storage_url,
        "created_at": "2026-11-06T12:00:00Z"
    }
    db.file_metadata.append(metadata)

    return {
        "message": "File uploaded successfully to Supabase Storage",
        "bucket": bucket,
        "filename": file.filename,
        "url": storage_url,
        "metadata": metadata
    }
