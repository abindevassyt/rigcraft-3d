"""Redis-backed rate limiting for AI Mode endpoints to control LLM API costs."""

import asyncio
import logging

from fastapi import Depends, HTTPException, Request, status

from app.clients import get_redis
from app.middleware.auth import TokenUser, get_current_user
from app.models.enums import UserRole

logger = logging.getLogger(__name__)


async def enforce_ai_rate_limit(
    request: Request,
    user: TokenUser = Depends(get_current_user),
) -> None:
    """Enforce Redis fixed-window rate limits (1/day for Guest, 10/min for authenticated)."""
    client_ip = request.client.host if request.client else "unknown"

    if user.role == UserRole.GUEST:
        key = f"rl:ai:guest:{client_ip}"
        limit = 1
        window_seconds = 86400
    else:
        key = f"rl:ai:user:{user.user_id}"
        limit = 10
        window_seconds = 60

    try:
        redis_client = get_redis()
        current = await asyncio.wait_for(redis_client.incr(key), timeout=0.5)
        if current == 1:
            await asyncio.wait_for(
                redis_client.expire(key, window_seconds), timeout=0.5
            )
        if current > limit:
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail=(
                    "AI Mode rate limit exceeded. "
                    + (
                        "Guests are limited to 1 trial build per day; sign in for more."
                        if user.role == UserRole.GUEST
                        else "Please wait a minute before generating another build."
                    )
                ),
            )
    except HTTPException:
        raise
    except Exception as exc:
        # Fail-open if Redis is unavailable in local dev/unit tests
        logger.warning("Redis rate limiter skipped: %s", exc)
