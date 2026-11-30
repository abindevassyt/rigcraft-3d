from datetime import datetime, timezone
from decimal import Decimal
import uuid
from typing import Any, Dict, List, Optional

from sqlalchemy import (
    Boolean,
    DateTime,
    Enum as SAEnum,
    ForeignKey,
    Index,
    Integer,
    Numeric,
    String,
)
from sqlalchemy.dialects.postgresql import JSONB, UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base
from app.models.enums import PartCategory


class Part(Base):
    """Master hardware & peripheral catalog table."""

    __tablename__ = "parts"
    __table_args__ = (
        Index("ix_parts_category_brand", "category", "brand"),
        Index("ix_parts_specs_gin", "specs", postgresql_using="gin"),
    )

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    category: Mapped[PartCategory] = mapped_column(
        SAEnum(
            PartCategory,
            name="part_category_enum",
            values_callable=lambda obj: [e.value for e in obj],
        ),
        nullable=False,
        index=True,
    )
    brand: Mapped[str] = mapped_column(String(80), nullable=False, index=True)
    model_name: Mapped[str] = mapped_column(String(160), nullable=False)
    release_year: Mapped[int] = mapped_column(Integer, nullable=False)
    msrp: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)
    dimensions_mm: Mapped[Dict[str, float]] = mapped_column(
        JSONB, nullable=False, default=dict
    )
    weight_g: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    tdp_watts: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    color: Mapped[str] = mapped_column(String(40), nullable=False, default="Black")
    model_3d_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    is_hero_3d: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)
    image_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    specs: Mapped[Dict[str, Any]] = mapped_column(
        JSONB, nullable=False, default=dict
    )

    retailer_prices: Mapped[List["RetailerPrice"]] = relationship(
        back_populates="part", cascade="all, delete-orphan"
    )
    price_history: Mapped[List["PriceHistory"]] = relationship(
        back_populates="part", cascade="all, delete-orphan"
    )


class RetailerPrice(Base):
    """Live per-retailer pricing and stock status for a part."""

    __tablename__ = "retailer_prices"
    __table_args__ = (
        Index("ix_retailer_prices_part_region", "part_id", "region"),
    )

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    part_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("parts.id", ondelete="CASCADE"), nullable=False
    )
    retailer_name: Mapped[str] = mapped_column(String(100), nullable=False)
    region: Mapped[str] = mapped_column(String(16), nullable=False, default="US")
    currency: Mapped[str] = mapped_column(String(8), nullable=False, default="USD")
    price: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)
    in_stock: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
    affiliate_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    last_updated: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
    )

    part: Mapped["Part"] = relationship(back_populates="retailer_prices")


class PriceHistory(Base):
    """TimescaleDB hypertable tracking historical price points."""

    __tablename__ = "price_history"
    __table_args__ = (
        Index("ix_price_history_part_recorded", "part_id", "recorded_at"),
    )

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    recorded_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        primary_key=True,
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
    )
    part_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("parts.id", ondelete="CASCADE"), nullable=False
    )
    price: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)

    part: Mapped["Part"] = relationship(back_populates="price_history")
