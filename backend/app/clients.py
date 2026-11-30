from typing import Optional

from meilisearch_python_sdk import AsyncClient as MeilisearchAsyncClient
import redis.asyncio as aioredis

from app.config import get_settings

_redis_client: Optional[aioredis.Redis] = None
_meili_client: Optional[MeilisearchAsyncClient] = None


def get_redis() -> aioredis.Redis:
    """Return singleton async Redis client."""
    global _redis_client
    if _redis_client is None:
        settings = get_settings()
        _redis_client = aioredis.from_url(
            settings.REDIS_URL,
            encoding="utf-8",
            decode_responses=True,
            socket_connect_timeout=0.5,
            socket_timeout=0.5,
        )
    return _redis_client


def get_meilisearch() -> MeilisearchAsyncClient:
    """Return singleton async Meilisearch client."""
    global _meili_client
    if _meili_client is None:
        settings = get_settings()
        _meili_client = MeilisearchAsyncClient(
            url=settings.MEILISEARCH_URL,
            api_key=settings.MEILISEARCH_API_KEY,
        )
    return _meili_client


async def close_clients() -> None:
    """Close external client connections on application shutdown."""
    global _redis_client, _meili_client
    if _redis_client is not None:
        await _redis_client.aclose()
        _redis_client = None
    if _meili_client is not None:
        await _meili_client.aclose()
        _meili_client = None
