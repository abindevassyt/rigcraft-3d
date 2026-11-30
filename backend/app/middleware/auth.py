"""JWT authentication and 5-role RBAC enforcement for RigCraft 3D."""

from datetime import datetime, timedelta, timezone
from typing import Iterable, Optional
import uuid

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jose import JWTError, jwt
from pydantic import BaseModel

from app.config import get_settings
from app.models.enums import UserRole

_bearer = HTTPBearer(auto_error=False)


class TokenUser(BaseModel):
    user_id: str
    email: str
    username: str
    role: UserRole


def create_access_token(
    *,
    user_id: str,
    email: str,
    username: str,
    role: UserRole,
    expires_minutes: Optional[int] = None,
) -> str:
    settings = get_settings()
    exp = datetime.now(timezone.utc) + timedelta(
        minutes=expires_minutes or settings.JWT_EXPIRE_MINUTES
    )
    payload = {
        "sub": user_id,
        "email": email,
        "username": username,
        "role": role.value,
        "exp": exp,
    }
    return jwt.encode(
        payload, settings.JWT_SECRET_KEY, algorithm=settings.JWT_ALGORITHM
    )


async def get_current_user(
    creds: Optional[HTTPAuthorizationCredentials] = Depends(_bearer),
) -> TokenUser:
    """Decode Bearer JWT or fall back to unauthenticated GUEST principal."""
    if creds is None or not creds.credentials:
        return TokenUser(
            user_id=str(uuid.UUID(int=0)),
            email="guest@rigcraft3d.local",
            username="guest",
            role=UserRole.GUEST,
        )

    settings = get_settings()
    try:
        payload = jwt.decode(
            creds.credentials,
            settings.JWT_SECRET_KEY,
            algorithms=[settings.JWT_ALGORITHM],
        )
        role_str = payload.get("role", UserRole.BUILDER.value)
        return TokenUser(
            user_id=str(payload["sub"]),
            email=str(payload.get("email", "")),
            username=str(payload.get("username", "builder")),
            role=UserRole(role_str),
        )
    except (JWTError, KeyError, ValueError) as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired authentication token.",
        ) from exc


def require_roles(allowed: Iterable[UserRole]):
    """FastAPI dependency enforcing RBAC role membership."""
    allowed_set = set(allowed)

    async def _guard(user: TokenUser = Depends(get_current_user)) -> TokenUser:
        if user.role not in allowed_set:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=(
                    f"Role '{user.role.value}' is not permitted for this action. "
                    f"Required: {[r.value for r in allowed_set]}"
                ),
            )
        return user

    return _guard
