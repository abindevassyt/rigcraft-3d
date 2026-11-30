"""Syncs PostgreSQL Part records into Meilisearch with parametric facets."""

from typing import Any, Dict, List

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.clients import get_meilisearch
from app.models.part import Part

PARTS_INDEX = "parts"

FILTERABLE_ATTRIBUTES = [
    "category",
    "brand",
    "price",
    "color",
    "socket",
    "ram_type",
    "panel_type",
    "refresh_rate_hz",
    "switch_type",
]

SORTABLE_ATTRIBUTES = [
    "price",
    "release_year",
    "tdp_watts",
]


def part_to_search_doc(part: Part) -> Dict[str, Any]:
    """Convert a SQLAlchemy Part ORM instance to a Meilisearch document."""
    in_stock_prices = [
        float(rp.price) for rp in (part.retailer_prices or []) if rp.in_stock
    ]
    best_price = min(in_stock_prices) if in_stock_prices else float(part.msrp)
    specs = part.specs or {}

    return {
        "id": str(part.id),
        "category": part.category.value,
        "brand": part.brand,
        "model_name": part.model_name,
        "release_year": part.release_year,
        "msrp": float(part.msrp),
        "price": best_price,
        "color": part.color,
        "tdp_watts": part.tdp_watts,
        "weight_g": part.weight_g,
        "dimensions_mm": part.dimensions_mm or {},
        "model_3d_url": part.model_3d_url,
        "is_hero_3d": part.is_hero_3d,
        "image_url": part.image_url,
        "socket": specs.get("socket"),
        "ram_type": specs.get("ram_type"),
        "panel_type": specs.get("panel_type"),
        "refresh_rate_hz": specs.get("refresh_rate_hz"),
        "switch_type": specs.get("switch_type"),
        "specs": specs,
    }


async def sync_parts_to_meilisearch(db: AsyncSession) -> int:
    """Fetch all parts from PostgreSQL and index them into Meilisearch."""
    result = await db.execute(
        select(Part).options(selectinload(Part.retailer_prices))
    )
    parts: List[Part] = list(result.scalars().all())
    docs = [part_to_search_doc(p) for p in parts]

    client = get_meilisearch()
    index = client.index(PARTS_INDEX)
    await index.update_filterable_attributes(FILTERABLE_ATTRIBUTES)
    await index.update_sortable_attributes(SORTABLE_ATTRIBUTES)

    if docs:
        await index.add_documents(docs, primary_key="id")

    return len(docs)
