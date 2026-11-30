"""Catalog, Meilisearch parametric search, comparison, and build validation API."""

from math import ceil
from typing import Any, Dict, List, Optional
import uuid

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.clients import get_meilisearch
from app.database import get_db
from app.models.build import Build
from app.models.enums import CompatibilityStatus, PartCategory
from app.models.part import Part
from app.schemas.catalog import (
    BuildValidateResponse,
    CompareSpecRow,
    DraftBuildValidateRequest,
    PaginatedPartsResponse,
    PartCompareResponse,
    PartOut,
    RetailerPriceOut,
    SearchSyncResponse,
)
from app.services.bottleneck_estimator import BottleneckEstimator
from app.services.compatibility_engine import CompatibilityEngine, PartInput
from app.services.search_sync import PARTS_INDEX, sync_parts_to_meilisearch

parts_router = APIRouter(prefix="/parts", tags=["Catalog & Search"])
builds_router = APIRouter(prefix="/builds", tags=["Build Validation"])

_compat_engine = CompatibilityEngine()
_bottleneck_estimator = BottleneckEstimator()


def _part_to_out(part: Part) -> PartOut:
    prices = [
        RetailerPriceOut(
            retailer_name=rp.retailer_name,
            region=rp.region,
            currency=rp.currency,
            price=float(rp.price),
            in_stock=rp.in_stock,
            affiliate_url=rp.affiliate_url,
        )
        for rp in (part.retailer_prices or [])
    ]
    in_stock = [p.price for p in prices if p.in_stock]
    best_price = min(in_stock) if in_stock else float(part.msrp)
    return PartOut(
        id=str(part.id),
        category=part.category,
        brand=part.brand,
        model_name=part.model_name,
        release_year=part.release_year,
        msrp=float(part.msrp),
        best_price=best_price,
        dimensions_mm=part.dimensions_mm or {},
        weight_g=part.weight_g,
        tdp_watts=part.tdp_watts,
        color=part.color,
        model_3d_url=part.model_3d_url,
        is_hero_3d=part.is_hero_3d,
        image_url=part.image_url,
        specs=part.specs or {},
        retailer_prices=prices,
    )


def _part_to_input(part: Part) -> PartInput:
    return PartInput(
        id=str(part.id),
        category=part.category,
        brand=part.brand,
        model_name=part.model_name,
        dimensions_mm=part.dimensions_mm or {},
        tdp_watts=part.tdp_watts,
        specs=part.specs or {},
    )


def _build_meili_filters(
    category: Optional[PartCategory],
    brand: Optional[str],
    min_price: Optional[float],
    max_price: Optional[float],
    color: Optional[str],
    socket: Optional[str],
    ram_type: Optional[str],
    panel_type: Optional[str],
    refresh_rate_hz: Optional[int],
    switch_type: Optional[str],
) -> List[str]:
    filters: List[str] = []
    if category:
        filters.append(f'category = "{category.value}"')
    if brand:
        filters.append(f'brand = "{brand}"')
    if color:
        filters.append(f'color = "{color}"')
    if min_price is not None:
        filters.append(f"price >= {min_price}")
    if max_price is not None:
        filters.append(f"price <= {max_price}")
    if socket:
        filters.append(f'socket = "{socket}"')
    if ram_type:
        filters.append(f'ram_type = "{ram_type}"')
    if panel_type:
        filters.append(f'panel_type = "{panel_type}"')
    if refresh_rate_hz is not None:
        filters.append(f"refresh_rate_hz >= {refresh_rate_hz}")
    if switch_type:
        filters.append(f'switch_type = "{switch_type}"')
    return filters


async def _load_build_parts(
    db: AsyncSession, build_id: uuid.UUID
) -> List[PartInput]:
    build_res = await db.execute(select(Build).where(Build.id == build_id))
    build = build_res.scalar_one_or_none()
    if build is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Build {build_id} not found.",
        )

    raw_items = (build.selected_parts or []) + (build.selected_accessories or [])
    part_ids: List[uuid.UUID] = []
    for entry in raw_items:
        raw_id = entry.get("part_id") if isinstance(entry, dict) else entry
        if raw_id:
            try:
                part_ids.append(uuid.UUID(str(raw_id)))
            except ValueError:
                continue

    if not part_ids:
        return []

    parts_res = await db.execute(select(Part).where(Part.id.in_(part_ids)))
    return [_part_to_input(p) for p in parts_res.scalars().all()]


def _filter_compatible_candidates(
    candidates: List[PartOut],
    existing_parts: List[PartInput],
) -> List[PartOut]:
    if not existing_parts:
        return candidates

    compatible: List[PartOut] = []
    for cand in candidates:
        cand_input = PartInput(
            id=cand.id,
            category=cand.category,
            brand=cand.brand,
            model_name=cand.model_name,
            dimensions_mm=cand.dimensions_mm,
            tdp_watts=cand.tdp_watts,
            specs=cand.specs,
        )
        # Replace any existing part in the same single-slot category when testing
        merged = [
            p
            for p in existing_parts
            if p.category != cand.category
            or cand.category in {PartCategory.RAM, PartCategory.STORAGE, PartCategory.FAN, PartCategory.MONITOR}
        ]
        merged.append(cand_input)
        report = _compat_engine.validate(merged, strict_mode=False)
        if report.status != CompatibilityStatus.ERROR:
            compatible.append(cand)
    return compatible


@parts_router.post(
    "/sync-search",
    response_model=SearchSyncResponse,
    summary="Sync all PostgreSQL parts into Meilisearch",
)
async def sync_search_index(db: AsyncSession = Depends(get_db)) -> SearchSyncResponse:
    count = await sync_parts_to_meilisearch(db)
    return SearchSyncResponse(indexed_count=count, index_name=PARTS_INDEX)


@parts_router.get(
    "",
    response_model=PaginatedPartsResponse,
    summary="Search and filter parts with optional build compatibility filtering",
)
async def list_parts(
    q: str = Query(default="", description="Full-text search query"),
    category: Optional[PartCategory] = Query(default=None),
    brand: Optional[str] = Query(default=None),
    min_price: Optional[float] = Query(default=None, ge=0),
    max_price: Optional[float] = Query(default=None, ge=0),
    color: Optional[str] = Query(default=None),
    socket: Optional[str] = Query(default=None),
    ram_type: Optional[str] = Query(default=None),
    panel_type: Optional[str] = Query(default=None),
    refresh_rate_hz: Optional[int] = Query(default=None, ge=1),
    switch_type: Optional[str] = Query(default=None),
    sort_by: Optional[str] = Query(
        default=None, pattern="^(price|release_year|tdp_watts)$"
    ),
    sort_order: str = Query(default="asc", pattern="^(asc|desc)$"),
    compatible_with_build_id: Optional[uuid.UUID] = Query(default=None),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
) -> PaginatedPartsResponse:
    existing_parts: List[PartInput] = []
    if compatible_with_build_id is not None:
        existing_parts = await _load_build_parts(db, compatible_with_build_id)

    meili_filters = _build_meili_filters(
        category,
        brand,
        min_price,
        max_price,
        color,
        socket,
        ram_type,
        panel_type,
        refresh_rate_hz,
        switch_type,
    )
    sort_list = [f"{sort_by}:{sort_order}"] if sort_by else None

    items: List[PartOut] = []
    used_meili = False
    try:
        client = get_meilisearch()
        index = client.index(PARTS_INDEX)
        search_res = await index.search(
            q,
            limit=200 if compatible_with_build_id else page_size,
            offset=0 if compatible_with_build_id else (page - 1) * page_size,
            filter=" AND ".join(meili_filters) if meili_filters else None,
            sort=sort_list,
        )
        hits = search_res.hits or []
        if hits or q or meili_filters:
            used_meili = True
            items = [
                PartOut(
                    id=h["id"],
                    category=PartCategory(h["category"]),
                    brand=h["brand"],
                    model_name=h["model_name"],
                    release_year=int(h["release_year"]),
                    msrp=float(h["msrp"]),
                    best_price=float(h["price"]),
                    dimensions_mm=h.get("dimensions_mm") or {},
                    weight_g=int(h.get("weight_g", 0)),
                    tdp_watts=int(h.get("tdp_watts", 0)),
                    color=h.get("color", "Black"),
                    model_3d_url=h.get("model_3d_url"),
                    is_hero_3d=bool(h.get("is_hero_3d", False)),
                    image_url=h.get("image_url"),
                    specs=h.get("specs") or {},
                )
                for h in hits
            ]
            total = int(search_res.estimated_total_hits or len(items))
    except Exception:
        used_meili = False

    if not used_meili:
        stmt = select(Part).options(selectinload(Part.retailer_prices))
        if category:
            stmt = stmt.where(Part.category == category)
        if brand:
            stmt = stmt.where(Part.brand.ilike(brand))
        if color:
            stmt = stmt.where(Part.color.ilike(color))
        if q:
            like = f"%{q}%"
            stmt = stmt.where(
                Part.model_name.ilike(like) | Part.brand.ilike(like)
            )

        res = await db.execute(stmt)
        db_parts = [_part_to_out(p) for p in res.scalars().all()]

        # Apply JSONB & price filters cleanly in Python fallback
        filtered: List[PartOut] = []
        for p in db_parts:
            if min_price is not None and p.best_price < min_price:
                continue
            if max_price is not None and p.best_price > max_price:
                continue
            if socket and p.specs.get("socket") != socket:
                continue
            if ram_type and p.specs.get("ram_type") != ram_type:
                continue
            if panel_type and p.specs.get("panel_type") != panel_type:
                continue
            if (
                refresh_rate_hz is not None
                and int(p.specs.get("refresh_rate_hz", 0)) < refresh_rate_hz
            ):
                continue
            if switch_type and p.specs.get("switch_type") != switch_type:
                continue
            filtered.append(p)

        if sort_by == "price":
            filtered.sort(key=lambda x: x.best_price, reverse=(sort_order == "desc"))
        elif sort_by == "release_year":
            filtered.sort(
                key=lambda x: x.release_year, reverse=(sort_order == "desc")
            )
        elif sort_by == "tdp_watts":
            filtered.sort(key=lambda x: x.tdp_watts, reverse=(sort_order == "desc"))

        if compatible_with_build_id is not None:
            filtered = _filter_compatible_candidates(filtered, existing_parts)

        total = len(filtered)
        start = (page - 1) * page_size
        items = filtered[start : start + page_size]
    elif compatible_with_build_id is not None:
        items = _filter_compatible_candidates(items, existing_parts)
        total = len(items)
        start = (page - 1) * page_size
        items = items[start : start + page_size]

    total_pages = max(1, ceil(total / page_size)) if total > 0 else 1
    return PaginatedPartsResponse(
        items=items,
        total=total,
        page=page,
        page_size=page_size,
        total_pages=total_pages,
    )


@parts_router.get(
    "/compare",
    response_model=PartCompareResponse,
    summary="Compare up to 4 parts in a normalized spec-diff matrix",
)
async def compare_parts(
    ids: List[uuid.UUID] = Query(
        ...,
        description="1 to 4 part UUIDs to compare",
    ),
    db: AsyncSession = Depends(get_db),
) -> PartCompareResponse:
    if len(ids) < 1 or len(ids) > 4:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Provide between 1 and 4 part IDs for comparison.",
        )

    res = await db.execute(
        select(Part)
        .options(selectinload(Part.retailer_prices))
        .where(Part.id.in_(ids))
    )
    parts_list = [_part_to_out(p) for p in res.scalars().all()]
    if not parts_list:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No matching parts found for the given IDs.",
        )

    all_spec_keys: set[str] = set()
    for p in parts_list:
        all_spec_keys.update(p.specs.keys())

    matrix: List[CompareSpecRow] = [
        CompareSpecRow(
            attribute="brand",
            values={p.id: p.brand for p in parts_list},
        ),
        CompareSpecRow(
            attribute="best_price",
            values={p.id: p.best_price for p in parts_list},
        ),
        CompareSpecRow(
            attribute="tdp_watts",
            values={p.id: p.tdp_watts for p in parts_list},
        ),
        CompareSpecRow(
            attribute="release_year",
            values={p.id: p.release_year for p in parts_list},
        ),
        CompareSpecRow(
            attribute="dimensions_mm",
            values={p.id: p.dimensions_mm for p in parts_list},
        ),
    ]

    for key in sorted(all_spec_keys):
        matrix.append(
            CompareSpecRow(
                attribute=key,
                values={p.id: p.specs.get(key) for p in parts_list},
            )
        )

    return PartCompareResponse(parts=parts_list, matrix=matrix)


@builds_router.post(
    "/validate",
    response_model=BuildValidateResponse,
    summary="Validate a draft build and return compatibility, wattage, bottleneck, and total price",
)
async def validate_draft_build(
    payload: DraftBuildValidateRequest,
    db: AsyncSession = Depends(get_db),
) -> BuildValidateResponse:
    if not payload.part_ids:
        empty_report = _compat_engine.validate(
            [],
            headroom_buffer=payload.headroom_buffer,
            strict_mode=payload.strict_mode,
        )
        return BuildValidateResponse(
            compatibility=empty_report,
            estimated_wattage=0,
            recommended_psu_wattage=0,
            total_price=0.0,
            bottleneck=_bottleneck_estimator.estimate(None, None),
            missing_part_ids=[],
        )

    res = await db.execute(
        select(Part)
        .options(selectinload(Part.retailer_prices))
        .where(Part.id.in_(payload.part_ids))
    )
    found_parts = list(res.scalars().all())
    found_ids = {p.id for p in found_parts}
    missing = [str(pid) for pid in payload.part_ids if pid not in found_ids]

    part_inputs = [_part_to_input(p) for p in found_parts]
    part_outs = [_part_to_out(p) for p in found_parts]

    compat_report = _compat_engine.validate(
        part_inputs,
        headroom_buffer=payload.headroom_buffer,
        strict_mode=payload.strict_mode,
    )

    cpu = next((p for p in part_inputs if p.category == PartCategory.CPU), None)
    gpu = next((p for p in part_inputs if p.category == PartCategory.GPU), None)
    bottleneck = _bottleneck_estimator.estimate(cpu, gpu)

    total_price = round(sum(p.best_price for p in part_outs), 2)

    return BuildValidateResponse(
        compatibility=compat_report,
        estimated_wattage=compat_report.estimated_wattage,
        recommended_psu_wattage=compat_report.recommended_psu_wattage,
        total_price=total_price,
        bottleneck=bottleneck,
        missing_part_ids=missing,
    )
