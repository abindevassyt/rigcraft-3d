"""Community Hub, Cloud Build Save, Upvotes, and PDF/CSV/Reddit Markdown BOM Export."""

import csv
import io
from typing import Any, Dict, List, Optional
import uuid

from fastapi import APIRouter, Depends, HTTPException, Query, Response, status
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.middleware.auth import TokenUser, require_roles
from app.models.build import Build
from app.models.enums import BuildMode, CompatibilityStatus, UserRole
from app.models.user import User

router = APIRouter(tags=["Builds & Community"])

_BUILDER_AND_ABOVE = [
    UserRole.BUILDER,
    UserRole.CREATOR,
    UserRole.VENDOR,
    UserRole.ADMIN,
]


class SaveBuildRequest(BaseModel):
    title: str = Field(min_length=2, max_length=160)
    mode: BuildMode = BuildMode.MANUAL
    selected_parts: List[Dict[str, Any]] = Field(default_factory=list)
    selected_accessories: List[Dict[str, Any]] = Field(default_factory=list)
    rgb_theme_config: Dict[str, Any] = Field(default_factory=dict)
    desk_layout: Dict[str, Any] = Field(default_factory=dict)
    total_price: float = 0.0
    estimated_wattage: int = 0
    compatibility_status: CompatibilityStatus = CompatibilityStatus.VALID
    is_public: bool = True


class BuildSummaryOut(BaseModel):
    id: str
    title: str
    mode: BuildMode
    total_price: float
    estimated_wattage: int
    compatibility_status: CompatibilityStatus
    is_public: bool
    likes_count: int
    selected_parts: List[Dict[str, Any]]
    selected_accessories: List[Dict[str, Any]]


def _to_summary(b: Build) -> BuildSummaryOut:
    return BuildSummaryOut(
        id=str(b.id),
        title=b.title,
        mode=b.mode,
        total_price=float(b.total_price),
        estimated_wattage=b.estimated_wattage,
        compatibility_status=b.compatibility_status,
        is_public=b.is_public,
        likes_count=b.likes_count,
        selected_parts=b.selected_parts or [],
        selected_accessories=b.selected_accessories or [],
    )


def _render_simple_pdf(title: str, lines: List[str]) -> bytes:
    """Generate a minimal valid PDF 1.4 document for BOM export."""
    safe_lines = [title, ""] + lines
    stream_cmds = ["BT", "/F1 11 Tf", "50 760 Td", "14 TL"]
    for line in safe_lines[:45]:
        escaped = line.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")
        stream_cmds.append(f"({escaped}) Tj T*")
    stream_cmds.append("ET")
    stream_data = "\n".join(stream_cmds).encode("latin-1", errors="replace")

    objs = [
        b"1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n",
        b"2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n",
        b"3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >> endobj\n",
        f"4 0 obj << /Length {len(stream_data)} >> stream\n".encode("ascii")
        + stream_data
        + b"\nendstream endobj\n",
        b"5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n",
    ]

    buf = io.BytesIO()
    buf.write(b"%PDF-1.4\n")
    offsets = []
    for obj in objs:
        offsets.append(buf.tell())
        buf.write(obj)
    xref_pos = buf.tell()
    buf.write(f"xref\n0 {len(objs) + 1}\n0000000000 65535 f \n".encode("ascii"))
    for off in offsets:
        buf.write(f"{off:010d} 00000 n \n".encode("ascii"))
    buf.write(
        f"trailer << /Size {len(objs) + 1} /Root 1 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode(
            "ascii"
        )
    )
    return buf.getvalue()


@router.post("/builds", response_model=BuildSummaryOut, status_code=status.HTTP_201_CREATED)
async def save_build(
    payload: SaveBuildRequest,
    db: AsyncSession = Depends(get_db),
    user: TokenUser = Depends(require_roles(_BUILDER_AND_ABOVE)),
) -> BuildSummaryOut:
    """Save a build to the cloud (blocked for unauthenticated Guests)."""
    try:
        uid: Optional[uuid.UUID] = uuid.UUID(user.user_id)
        exists = await db.execute(select(User.id).where(User.id == uid))
        if exists.scalar_one_or_none() is None:
            uid = None
    except ValueError:
        uid = None

    build = Build(
        id=uuid.uuid4(),
        user_id=uid,
        title=payload.title,
        mode=payload.mode,
        selected_parts=payload.selected_parts,
        selected_accessories=payload.selected_accessories,
        rgb_theme_config=payload.rgb_theme_config,
        desk_layout=payload.desk_layout,
        total_price=payload.total_price,
        estimated_wattage=payload.estimated_wattage,
        compatibility_status=payload.compatibility_status,
        is_public=payload.is_public,
    )
    db.add(build)
    await db.commit()
    return _to_summary(build)


@router.get("/community/builds", response_model=List[BuildSummaryOut])
async def list_community_builds(
    max_budget: Optional[float] = Query(default=None, ge=0),
    gpu_query: Optional[str] = Query(default=None),
    db: AsyncSession = Depends(get_db),
) -> List[BuildSummaryOut]:
    """Browse public community builds with optional budget and GPU filters."""
    stmt = (
        select(Build)
        .where(Build.is_public.is_(True))
        .order_by(Build.likes_count.desc(), Build.created_at.desc())
    )
    if max_budget is not None:
        stmt = stmt.where(Build.total_price <= max_budget)

    res = await db.execute(stmt)
    builds = list(res.scalars().all())

    if gpu_query:
        q_lower = gpu_query.lower()
        builds = [
            b
            for b in builds
            if any(
                q_lower in str(item).lower()
                for item in (b.selected_parts or [])
            )
        ]

    return [_to_summary(b) for b in builds]


@router.post("/community/builds/{build_id}/upvote", response_model=BuildSummaryOut)
async def upvote_build(
    build_id: uuid.UUID,
    db: AsyncSession = Depends(get_db),
    _user: TokenUser = Depends(require_roles(_BUILDER_AND_ABOVE)),
) -> BuildSummaryOut:
    res = await db.execute(select(Build).where(Build.id == build_id))
    build = res.scalar_one_or_none()
    if build is None:
        raise HTTPException(status_code=404, detail="Build not found.")
    build.likes_count += 1
    await db.commit()
    return _to_summary(build)


@router.get("/builds/{build_id}/export")
async def export_build_bom(
    build_id: uuid.UUID,
    format: str = Query(default="csv", pattern="^(csv|markdown|pdf)$"),
    db: AsyncSession = Depends(get_db),
) -> Response:
    """Export a build's Bill of Materials as CSV, Reddit Markdown, or PDF."""
    res = await db.execute(select(Build).where(Build.id == build_id))
    build = res.scalar_one_or_none()
    if build is None:
        raise HTTPException(status_code=404, detail="Build not found.")

    items = (build.selected_parts or []) + (build.selected_accessories or [])

    if format == "csv":
        out = io.StringIO()
        writer = csv.writer(out)
        writer.writerow(["Category", "Brand", "Model", "Price"])
        for item in items:
            writer.writerow([
                item.get("category", ""),
                item.get("brand", ""),
                item.get("model_name", ""),
                item.get("price", 0),
            ])
        writer.writerow(["TOTAL", "", "", float(build.total_price)])
        return Response(
            content=out.getvalue(),
            media_type="text/csv",
            headers={
                "Content-Disposition": f'attachment; filename="rigcraft-{build_id}.csv"'
            },
        )

    if format == "markdown":
        lines = [
            f"### {build.title} (Est. {build.estimated_wattage}W | ${float(build.total_price):.2f})",
            "",
            "| Category | Part | Price |",
            "| :--- | :--- | ---: |",
        ]
        for item in items:
            cat = item.get("category", "")
            name = f"{item.get('brand', '')} {item.get('model_name', '')}".strip()
            price = float(item.get("price", 0))
            lines.append(f"| **{cat}** | {name} | ${price:.2f} |")
        lines.append(f"| **Total** | | **${float(build.total_price):.2f}** |")
        return Response(content="\n".join(lines), media_type="text/markdown")

    pdf_lines = [
        f"Total Price: ${float(build.total_price):.2f} | Est. Wattage: {build.estimated_wattage}W",
        "-" * 60,
    ] + [
        f"{item.get('category', '')}: {item.get('brand', '')} {item.get('model_name', '')} (${float(item.get('price', 0)):.2f})"
        for item in items
    ]
    pdf_bytes = _render_simple_pdf(build.title, pdf_lines)
    return Response(
        content=pdf_bytes,
        media_type="application/pdf",
        headers={
            "Content-Disposition": f'attachment; filename="rigcraft-{build_id}.pdf"'
        },
    )
