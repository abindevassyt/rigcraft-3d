from decimal import Decimal
import uuid
from unittest.mock import AsyncMock, MagicMock

from fastapi.testclient import TestClient

from app.database import get_db
from app.main import app
from app.middleware.auth import create_access_token
from app.models.build import Build
from app.models.enums import BuildMode, CompatibilityStatus, UserRole


def test_guest_cannot_save_build_or_create_admin_rule() -> None:
    client = TestClient(app)

    save_resp = client.post("/api/v1/builds", json={"title": "Guest Build"})
    assert save_resp.status_code == 403

    rule_resp = client.post(
        "/api/v1/admin/rules",
        json={"rule_code": "TEST", "description": "desc"},
    )
    assert rule_resp.status_code == 403


def test_builder_blocked_from_vendor_and_admin_endpoints() -> None:
    token = create_access_token(
        user_id=str(uuid.uuid4()),
        email="b@rigcraft.dev",
        username="builder1",
        role=UserRole.BUILDER,
    )
    client = TestClient(app)
    headers = {"Authorization": f"Bearer {token}"}

    vendor_resp = client.post("/api/v1/vendor/parts/sync", json=[], headers=headers)
    assert vendor_resp.status_code == 403

    admin_resp = client.post(
        "/api/v1/admin/rules",
        json={"rule_code": "R1", "description": "d"},
        headers=headers,
    )
    assert admin_resp.status_code == 403


def test_admin_can_create_rule_and_bom_exports_work() -> None:
    admin_token = create_access_token(
        user_id=str(uuid.uuid4()),
        email="admin@rigcraft.dev",
        username="admin",
        role=UserRole.ADMIN,
    )
    build_id = uuid.uuid4()
    sample_build = Build(
        id=build_id,
        title="1440p Beast",
        mode=BuildMode.MANUAL,
        selected_parts=[
            {"category": "CPU", "brand": "AMD", "model_name": "7800X3D", "price": 449.0},
            {"category": "GPU", "brand": "NVIDIA", "model_name": "RTX 4070 Super", "price": 599.0},
        ],
        selected_accessories=[],
        rgb_theme_config={},
        desk_layout={},
        total_price=Decimal("1048.00"),
        estimated_wattage=375,
        compatibility_status=CompatibilityStatus.VALID,
        is_public=True,
        likes_count=5,
    )

    mock_result = MagicMock()
    mock_result.scalar_one_or_none.return_value = sample_build

    mock_db = AsyncMock()
    mock_db.execute.return_value = mock_result
    mock_db.add = MagicMock()
    mock_db.commit = AsyncMock()

    async def override_get_db():
        yield mock_db

    app.dependency_overrides[get_db] = override_get_db
    try:
        client = TestClient(app)
        admin_resp = client.post(
            "/api/v1/admin/rules",
            json={"rule_code": "MAX_LEN", "description": "Check length"},
            headers={"Authorization": f"Bearer {admin_token}"},
        )
        assert admin_resp.status_code == 200

        csv_resp = client.get(f"/api/v1/builds/{build_id}/export?format=csv")
        assert csv_resp.status_code == 200
        assert "7800X3D" in csv_resp.text

        md_resp = client.get(f"/api/v1/builds/{build_id}/export?format=markdown")
        assert md_resp.status_code == 200
        assert "| **CPU** |" in md_resp.text

        pdf_resp = client.get(f"/api/v1/builds/{build_id}/export?format=pdf")
        assert pdf_resp.status_code == 200
        assert pdf_resp.content.startswith(b"%PDF-1.4")
    finally:
        app.dependency_overrides.clear()


def test_signup_login_and_news_endpoints() -> None:
    client = TestClient(app)
    email = f"user_{uuid.uuid4().hex[:8]}@rigcraft.dev"
    signup_resp = client.post(
        "/api/v1/auth/signup",
        json={
            "email": email,
            "username": "newbuilder",
            "password": "secret123",
            "role": "BUILDER",
        },
    )
    assert signup_resp.status_code == 201
    assert signup_resp.json()["access_token"]

    login_resp = client.post(
        "/api/v1/auth/login",
        json={"email": email, "password": "secret123"},
    )
    assert login_resp.status_code == 200
    assert login_resp.json()["role"] == "BUILDER"

    bad_login = client.post(
        "/api/v1/auth/login",
        json={"email": email, "password": "wrong"},
    )
    assert bad_login.status_code == 401

    news_resp = client.get("/api/v1/news")
    assert news_resp.status_code == 200
    assert len(news_resp.json()) >= 1
