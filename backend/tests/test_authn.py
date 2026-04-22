import jwt
import pytest
from fastapi import HTTPException

from app.authn import resolve_user_id
from app.config import Settings


def test_resolve_user_id_dev_default():
    s = Settings.model_validate(
        {
            "database_url": "postgresql+psycopg2://localhost/test",
            "auth_enforce": False,
            "default_dev_user_id": "00000000-0000-0000-0000-000000000001",
        }
    )
    uid = resolve_user_id(None, None, s)
    assert uid == "00000000-0000-0000-0000-000000000001"


def test_resolve_user_id_x_header():
    s = Settings.model_validate(
        {
            "database_url": "postgresql+psycopg2://localhost/test",
            "auth_enforce": True,
        }
    )
    uid = resolve_user_id(
        None,
        "11111111-1111-4111-8111-111111111111",
        s,
    )
    assert uid == "11111111-1111-4111-8111-111111111111"


def test_resolve_user_id_enforce_requires_creds():
    s = Settings.model_validate(
        {
            "database_url": "postgresql+psycopg2://localhost/test",
            "auth_enforce": True,
        }
    )
    with pytest.raises(HTTPException) as exc:
        resolve_user_id(None, None, s)
    assert exc.value.status_code == 401


def test_resolve_user_id_bearer_jwt():
    secret = "unit-test-secret"
    token = jwt.encode(
        {"sub": "22222222-2222-4222-8222-222222222222"},
        secret,
        algorithm="HS256",
    )
    s = Settings.model_validate(
        {
            "database_url": "postgresql+psycopg2://localhost/test",
            "auth_enforce": True,
            "jwt_secret": secret,
        }
    )
    uid = resolve_user_id(f"Bearer {token}", None, s)
    assert uid == "22222222-2222-4222-8222-222222222222"
