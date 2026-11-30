from unittest.mock import AsyncMock, patch

from fastapi.testclient import TestClient

from app.main import app
from app.routers.health import ServiceStatus

client = TestClient(app)


def test_root_endpoint() -> None:
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert data["name"] == "RigCraft 3D API"
    assert data["health"] == "/api/v1/health"


def test_health_endpoint_all_up() -> None:
    up_pg = ServiceStatus(status="up", detail="PostgreSQL connected")
    up_rd = ServiceStatus(status="up", detail="PONG")
    up_ms = ServiceStatus(status="up", detail="Meilisearch available")
    up_mn = ServiceStatus(status="up", detail="MinIO live")

    with (
        patch("app.routers.health._check_postgres", new=AsyncMock(return_value=up_pg)),
        patch("app.routers.health._check_redis", new=AsyncMock(return_value=up_rd)),
        patch("app.routers.health._check_meilisearch", new=AsyncMock(return_value=up_ms)),
        patch("app.routers.health._check_minio", new=AsyncMock(return_value=up_mn)),
    ):
        response = client.get("/api/v1/health")

    assert response.status_code == 200
    payload = response.json()
    assert payload["status"] == "healthy"
    assert payload["dependencies"]["postgresql"]["status"] == "up"
    assert payload["dependencies"]["redis"]["status"] == "up"
    assert payload["dependencies"]["meilisearch"]["status"] == "up"
    assert payload["dependencies"]["minio"]["status"] == "up"


def test_health_endpoint_degraded_when_dependency_down() -> None:
    up_pg = ServiceStatus(status="up", detail="PostgreSQL connected")
    down_rd = ServiceStatus(status="down", detail="Connection refused")
    up_ms = ServiceStatus(status="up", detail="Meilisearch available")
    up_mn = ServiceStatus(status="up", detail="MinIO live")

    with (
        patch("app.routers.health._check_postgres", new=AsyncMock(return_value=up_pg)),
        patch("app.routers.health._check_redis", new=AsyncMock(return_value=down_rd)),
        patch("app.routers.health._check_meilisearch", new=AsyncMock(return_value=up_ms)),
        patch("app.routers.health._check_minio", new=AsyncMock(return_value=up_mn)),
    ):
        response = client.get("/api/v1/health")

    assert response.status_code == 200
    payload = response.json()
    assert payload["status"] == "degraded"
    assert payload["dependencies"]["redis"]["status"] == "down"
