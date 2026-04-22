from __future__ import annotations
from fastapi import APIRouter

from ..config import settings

router = APIRouter(tags=["health"])


@router.get("/health")
def health_check():
    return {
        "status": "ok",
        "app_env": settings.app_env,
        "auth_enforce": settings.auth_enforce,
        "jwt_configured": bool(settings.jwt_secret),
    }
