from __future__ import annotations
from typing import Annotated

from fastapi import Depends, Header

from .authn import UserContext, resolve_user_id
from .config import Settings, settings as app_settings


def get_settings() -> Settings:
    return app_settings


def get_user_context(
    settings: Annotated[Settings, Depends(get_settings)],
    authorization: Annotated[str | None, Header(default=None)],
    x_user_id: Annotated[str | None, Header(default=None, alias="X-User-Id")],
) -> UserContext:
    user_id = resolve_user_id(authorization, x_user_id, settings)
    return UserContext(user_id=user_id)
