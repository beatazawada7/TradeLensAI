from __future__ import annotations

import uuid

import jwt
from fastapi import HTTPException, status
from pydantic import BaseModel

from .config import Settings


def is_uuid(value: str) -> bool:
    try:
        uuid.UUID(value)
    except ValueError:
        return False
    return True


def decode_bearer_sub(token: str, settings: Settings) -> str:
    if not settings.jwt_secret:
        raise HTTPException(
            status_code=status.HTTP_501_NOT_IMPLEMENTED,
            detail="Server JWT secret not configured. Set SUPABASE_JWT_SECRET or JWT_SECRET in .env.",
        )
    try:
        payload = jwt.decode(
            token,
            settings.jwt_secret,
            algorithms=["HS256"],
            options={"verify_aud": False},
        )
    except jwt.PyJWTError as e:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
        ) from e
    sub = payload.get("sub")
    if not sub or not str(sub).strip():
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token missing subject (sub)",
        )
    return str(sub)


def resolve_user_id(
    authorization: str | None,
    x_user_id: str | None,
    settings: Settings,
) -> str:
    if authorization and authorization.lower().startswith("bearer "):
        token = authorization.split(" ", 1)[1].strip()
        if not token:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Empty bearer token")
        return decode_bearer_sub(token, settings)
    if x_user_id and x_user_id.strip():
        x_user_id = x_user_id.strip()
        if not is_uuid(x_user_id):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="X-User-Id must be a valid UUID",
            )
        return x_user_id
    if not settings.auth_enforce:
        if not is_uuid(settings.default_dev_user_id):
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="default_dev_user_id is not a valid UUID",
            )
        return settings.default_dev_user_id
    raise HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Authentication required (Bearer token or X-User-Id)",
    )


class UserContext(BaseModel):
    user_id: str
