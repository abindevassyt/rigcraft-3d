from typing import Any, Dict, List, Optional
import uuid

from pydantic import BaseModel, Field

from app.models.enums import PartCategory
from app.services.compatibility_engine import CompatibilityReport


class RetailerPriceOut(BaseModel):
    retailer_name: str
    region: str
    currency: str
    price: float
    in_stock: bool
    affiliate_url: Optional[str] = None


class PartOut(BaseModel):
    id: str
    category: PartCategory
    brand: str
    model_name: str
    release_year: int
    msrp: float
    best_price: float
    dimensions_mm: Dict[str, float] = Field(default_factory=dict)
    weight_g: int = 0
    tdp_watts: int = 0
    color: str = "Black"
    model_3d_url: Optional[str] = None
    is_hero_3d: bool = False
    image_url: Optional[str] = None
    specs: Dict[str, Any] = Field(default_factory=dict)
    retailer_prices: List[RetailerPriceOut] = Field(default_factory=list)


class PaginatedPartsResponse(BaseModel):
    items: List[PartOut]
    total: int
    page: int
    page_size: int
    total_pages: int


class DraftBuildValidateRequest(BaseModel):
    part_ids: List[uuid.UUID] = Field(default_factory=list)
    headroom_buffer: float = Field(default=0.25, ge=0.10, le=0.50)
    strict_mode: bool = True


class ResolutionBottleneck(BaseModel):
    resolution: str  # "1080p" | "1440p" | "4K"
    bottleneck_percent: float
    limiting_component: str  # "Balanced" | "CPU" | "GPU"
    summary: str


class BottleneckReport(BaseModel):
    resolutions: List[ResolutionBottleneck] = Field(default_factory=list)


class BuildValidateResponse(BaseModel):
    compatibility: CompatibilityReport
    estimated_wattage: int
    recommended_psu_wattage: int
    total_price: float
    bottleneck: BottleneckReport
    missing_part_ids: List[str] = Field(default_factory=list)


class CompareSpecRow(BaseModel):
    attribute: str
    values: Dict[str, Any]


class PartCompareResponse(BaseModel):
    parts: List[PartOut]
    matrix: List[CompareSpecRow]


class SearchSyncResponse(BaseModel):
    indexed_count: int
    index_name: str
