from __future__ import annotations

from pydantic import AliasChoices, Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    database_url: str
    openai_api_key: str | None = None
    openai_model: str = "gpt-4.1-mini"
    app_env: str = "development"
    # Supabase: Project Settings -> API -> JWT Secret
    jwt_secret: str | None = Field(
        default=None,
        validation_alias=AliasChoices("SUPABASE_JWT_SECRET", "JWT_SECRET"),
    )
    # If false: unauthenticated clients get default_dev_user_id (local MVP). If true: require Bearer or X-User-Id.
    auth_enforce: bool = False
    # Local single-user id when auth_enforce is false and no token/header (must be UUID for X-User-Id parity)
    default_dev_user_id: str = "00000000-0000-0000-0000-000000000001"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
        populate_by_name=True,
    )


settings = Settings()
