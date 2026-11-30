from datetime import datetime, timezone
from typing import Dict

from fastapi import APIRouter
import httpx
from pydantic import BaseModel
from sqlalchemy import text

from app.clients import get_meilisearch, get_redis
from app.config import get_settings
from app.database import AsyncSessionLocal

router = APIRouter(prefix="/health", tags=["Health"])


class ServiceStatus(BaseModel):
    status: str
    detail: str = ""


class HealthResponse(BaseModel):
    status: str
    service: str
    version: str
    timestamp: datetime
    dependencies: Dict[str, ServiceStatus]


async def _check_postgres() -> ServiceStatus:
    try:
        async with AsyncSessionLocal() as session:
            await session.execute(text("SELECT 1"))
        return ServiceStatus(status="up", detail="PostgreSQL connected")
    except Exception as exc:
        return ServiceStatus(status="down", detail=str(exc))


async def _check_redis() -> ServiceStatus:
    try:
        redis_client = get_redis()
        pong = await redis_client.ping()
        return ServiceStatus(
            status="up" if pong else "down",
            detail="PONG" if pong else "No ping response",
        )
    except Exception as exc:
        return ServiceStatus(status="down", detail=str(exc))


async def _check_meilisearch() -> ServiceStatus:
    try:
        meili_client = get_meilisearch()
        health = await meili_client.health()
        return ServiceStatus(status="up", detail=f"Meilisearch {health.status}")
    except Exception as exc:
        return ServiceStatus(status="down", detail=str(exc))


async def _check_minio() -> ServiceStatus:
    settings = get_settings()
    try:
        async with httpx.AsyncClient(timeout=2.0) as client:
            resp = await client.get(f"{settings.S3_ENDPOINT_URL}/minio/health/live")
            if resp.status_code == 200:
                return ServiceStatus(status="up", detail="MinIO live")
            return ServiceStatus(
                status="down", detail=f"HTTP {resp.status_code}"
            )
    except Exception as exc:
        return ServiceStatus(status="down", detail=str(exc))


@router.get("", response_model=HealthResponse, summary="Full system health check")
async def health_check() -> HealthResponse:
    """Probe FastAPI and all backing infrastructure services."""
    settings = get_settings()
    pg = await _check_postgres()
    rd = await _check_redis()
    ms = await _check_meilisearch()
    mn = await _check_minio()

    deps = {
        "postgresql": pg,
        "redis": rd,
        "meilisearch": ms,
        "minio": mn,
    }
    overall = "healthy" if all(d.status == "up" for d in deps.values()) else "degraded"

    return HealthResponse(
        status=overall,
        service=settings.APP_NAME,
        version="0.1.0",
        timestamp=datetime.now(timezone.utc),
        dependencies=deps,
    )
