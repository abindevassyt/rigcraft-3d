"""Authentication (Signup/Login/Token), Vendor Portal, and Admin Moderation endpoints."""

import hashlib
import secrets
import uuid
from typing import Any, Dict, List

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.middleware.auth import (
    TokenUser,
    create_access_token,
    get_current_user,
    require_roles,
)
from app.models.compatibility_rule import CompatibilityRule
from app.models.enums import PartCategory, UserRole
from app.models.part import Part

router = APIRouter(tags=["Auth & RBAC"])

# In-memory credential store for local/dev mode when PostgreSQL is offline
_LOCAL_USERS: Dict[str, Dict[str, Any]] = {}


def _hash_password(password: str, salt: str) -> str:
    return hashlib.sha256(f"{salt}:{password}".encode("utf-8")).hexdigest()


class SignupRequest(BaseModel):
    email: str = Field(min_length=4, max_length=255)
    username: str = Field(min_length=2, max_length=64)
    password: str = Field(min_length=6, max_length=128)
    role: UserRole = UserRole.BUILDER


class LoginRequest(BaseModel):
    email: str = Field(min_length=4, max_length=255)
    password: str = Field(min_length=1, max_length=128)


class TokenRequest(BaseModel):
    email: str
    username: str
    role: UserRole = UserRole.BUILDER


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_id: str
    email: str
    username: str
    role: UserRole


class VendorPartUpload(BaseModel):
    category: PartCategory
    brand: str
    model_name: str
    release_year: int = 2024
    msrp: float
    dimensions_mm: Dict[str, float] = Field(default_factory=dict)
    tdp_watts: int = 0
    color: str = "Black"
    model_3d_url: str | None = None
    is_hero_3d: bool = False
    specs: Dict[str, Any] = Field(default_factory=dict)


class AdminRuleCreate(BaseModel):
    rule_code: str
    description: str
    severity: str = "ERROR"
    rule_definition: Dict[str, Any] = Field(default_factory=dict)


@router.post("/auth/signup", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
async def signup(payload: SignupRequest) -> TokenResponse:
    """Register a new user account and return a signed JWT."""
    email_key = payload.email.strip().lower()
    if email_key in _LOCAL_USERS:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        )

    uid = str(uuid.uuid4())
    salt = secrets.token_hex(8)
    _LOCAL_USERS[email_key] = {
        "user_id": uid,
        "email": email_key,
        "username": payload.username.strip(),
        "role": payload.role,
        "salt": salt,
        "password_hash": _hash_password(payload.password, salt),
    }

    token = create_access_token(
        user_id=uid,
        email=email_key,
        username=payload.username.strip(),
        role=payload.role,
    )
    return TokenResponse(
        access_token=token,
        user_id=uid,
        email=email_key,
        username=payload.username.strip(),
        role=payload.role,
    )


@router.post("/auth/login", response_model=TokenResponse)
async def login(payload: LoginRequest) -> TokenResponse:
    """Authenticate an existing user and return a signed JWT."""
    email_key = payload.email.strip().lower()
    record = _LOCAL_USERS.get(email_key)
    if record is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password.",
        )

    expected_hash = _hash_password(payload.password, record["salt"])
    if not secrets.compare_digest(expected_hash, record["password_hash"]):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password.",
        )

    token = create_access_token(
        user_id=record["user_id"],
        email=record["email"],
        username=record["username"],
        role=record["role"],
    )
    return TokenResponse(
        access_token=token,
        user_id=record["user_id"],
        email=record["email"],
        username=record["username"],
        role=record["role"],
    )


@router.post("/auth/token", response_model=TokenResponse)
async def issue_token(payload: TokenRequest) -> TokenResponse:
    """Issue a signed JWT for local/OAuth2 session exchange."""
    uid = str(uuid.uuid4())
    token = create_access_token(
        user_id=uid,
        email=payload.email,
        username=payload.username,
        role=payload.role,
    )
    return TokenResponse(
        access_token=token,
        user_id=uid,
        email=payload.email,
        username=payload.username,
        role=payload.role,
    )


@router.get("/auth/me", response_model=TokenUser)
async def read_me(user: TokenUser = Depends(get_current_user)) -> TokenUser:
    return user


@router.post("/vendor/parts/sync")
async def vendor_sync_parts(
    parts: List[VendorPartUpload],
    db: AsyncSession = Depends(get_db),
    _vendor: TokenUser = Depends(require_roles([UserRole.VENDOR, UserRole.ADMIN])),
) -> Dict[str, Any]:
    """Vendor Partner portal endpoint to submit SKUs and official 3D assets."""
    created_ids: List[str] = []
    for item in parts:
        p = Part(
            id=uuid.uuid4(),
            category=item.category,
            brand=item.brand,
            model_name=item.model_name,
            release_year=item.release_year,
            msrp=item.msrp,
            dimensions_mm=item.dimensions_mm,
            tdp_watts=item.tdp_watts,
            color=item.color,
            model_3d_url=item.model_3d_url,
            is_hero_3d=item.is_hero_3d,
            specs=item.specs,
        )
        db.add(p)
        created_ids.append(str(p.id))
    await db.commit()
    return {"synced_count": len(created_ids), "part_ids": created_ids}


@router.post("/admin/rules")
async def admin_create_rule(
    payload: AdminRuleCreate,
    db: AsyncSession = Depends(get_db),
    _admin: TokenUser = Depends(require_roles([UserRole.ADMIN])),
) -> Dict[str, Any]:
    """Admin endpoint to create or moderate compatibility rules."""
    rule = CompatibilityRule(
        id=uuid.uuid4(),
        rule_code=payload.rule_code,
        description=payload.description,
        severity=payload.severity,
        rule_definition=payload.rule_definition,
        is_active=True,
    )
    db.add(rule)
    await db.commit()
    return {"id": str(rule.id), "rule_code": rule.rule_code}
