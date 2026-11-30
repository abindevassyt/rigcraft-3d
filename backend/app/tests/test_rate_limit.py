from unittest.mock import AsyncMock, MagicMock, patch

from fastapi.testclient import TestClient

from app.main import app


def test_ai_rate_limit_blocks_excess_guest_requests() -> None:
    mock_redis = MagicMock()
    mock_redis.incr = AsyncMock(return_value=2)
    mock_redis.expire = AsyncMock()

    with patch("app.middleware.rate_limit.get_redis", return_value=mock_redis):
        client = TestClient(app)
        resp = client.post("/api/v1/ai/generate", json={"total_budget": 2000})

    assert resp.status_code == 429
    assert "rate limit exceeded" in resp.json()["detail"].lower()
