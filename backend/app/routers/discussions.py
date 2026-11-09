import uuid
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from app.database import db
from app.auth import get_current_user
from app.schemas import PostCreateRequest, ReplyCreateRequest

router = APIRouter(prefix="/discussions", tags=["Feature 10: Peer Learning & Group Discussions"])

@router.get("/groups")
def get_groups():
    return db.discussion_groups

@router.get("/posts")
def get_posts(group_id: Optional[str] = None):
    posts = db.discussion_posts
    if group_id:
        posts = [p for p in posts if p["group_id"] == group_id]
    
    enriched = []
    for p in posts:
        replies = [r for r in db.discussion_replies if r["post_id"] == p["id"]]
        enriched.append({
            **p,
            "replies": replies,
            "replies_count": len(replies)
        })
    return enriched

@router.post("/posts")
def create_post(payload: PostCreateRequest, user: dict = Depends(get_current_user)):
    post_id = str(uuid.uuid4())
    new_post = {
        "id": post_id,
        "group_id": payload.group_id,
        "author_id": user["id"],
        "author_name": user["full_name"],
        "title": payload.title,
        "content": payload.content,
        "likes_count": 0,
        "replies_count": 0,
        "created_at": "2026-11-06T12:00:00Z"
    }
    db.discussion_posts.insert(0, new_post)
    return new_post

@router.post("/replies")
def add_reply(payload: ReplyCreateRequest, user: dict = Depends(get_current_user)):
    post = next((p for p in db.discussion_posts if p["id"] == payload.post_id), None)
    if not post:
        raise HTTPException(status_code=404, detail="Post not found")

    reply_id = str(uuid.uuid4())
    new_reply = {
        "id": reply_id,
        "post_id": payload.post_id,
        "author_id": user["id"],
        "author_name": user["full_name"],
        "content": payload.content,
        "created_at": "2026-11-06T12:00:00Z"
    }
    db.discussion_replies.append(new_reply)
    post["replies_count"] = post.get("replies_count", 0) + 1
    return new_reply

@router.post("/posts/{post_id}/like")
def like_post(post_id: str):
    post = next((p for p in db.discussion_posts if p["id"] == post_id), None)
    if not post:
        raise HTTPException(status_code=404, detail="Post not found")
    post["likes_count"] = post.get("likes_count", 0) + 1
    return {"likes_count": post["likes_count"]}
