from typing import Any, Dict, List, Optional
import uuid

from pydantic import BaseModel, Field

from app.models.enums import PartCategory
from app.services.compatibility_engine import CompatibilityReport


class AIQuestionnaireRequest(BaseModel):
    """Typed 25-question payload across 5 pillars."""

    # Pillar 1: Budget & Region (Q1-Q3)
    total_budget: float = Field(default=2000.0, ge=500.0, le=20000.0)
    strict_budget: bool = True
    currency: str = Field(default="USD", max_length=8)
    region: str = Field(default="US", max_length=16)
    budget_split_preference: str = Field(
        default="balanced", pattern="^(tower_heavy|balanced|peripheral_heavy)$"
    )

    # Pillar 2: Primary Workloads (Q4-Q8)
    primary_workload: str = Field(
        default="gaming", pattern="^(gaming|editing_3d|dev_ai|productivity)$"
    )
    target_resolution: str = Field(default="1440p", pattern="^(1080p|1440p|4K)$")
    target_fps: int = Field(default=144, ge=30, le=360)
    favorite_titles: List[str] = Field(default_factory=list)
    multitasking_heavy: bool = True

    # Pillar 3: Form Factor & Aesthetics (Q9-Q13)
    case_size: str = Field(
        default="Mid Tower", pattern="^(Full Tower|Mid Tower|Mini-ITX)$"
    )
    color_theme: str = Field(
        default="All-Black", pattern="^(All-Black|All-White|Dual-Tone)$"
    )
    rgb_preference: str = Field(
        default="Subtle", pattern="^(None|Subtle|Full ARGB)$"
    )
    glass_panel: bool = True
    acoustic_priority: str = Field(
        default="Balanced", pattern="^(Silent|Balanced|Max Airflow)$"
    )

    # Pillar 4: Performance & Future-Proofing (Q14-Q18)
    storage_tb: int = Field(default=2, ge=1, le=16)
    wifi_bluetooth_required: bool = True
    overclocking_interest: bool = False
    upgrade_horizon_years: int = Field(default=4, ge=1, le=10)
    brand_preferences: Dict[str, str] = Field(default_factory=dict)

    # Pillar 5: Accessories & Desk Ecosystem (Q19-Q25)
    desk_width_cm: int = Field(default=140, ge=80, le=300)
    desk_depth_cm: int = Field(default=70, ge=45, le=120)
    monitor_count: int = Field(default=1, ge=1, le=3)
    monitor_size_inch: int = Field(default=27, ge=21, le=49)
    monitor_panel_type: str = Field(default="IPS", pattern="^(Any|IPS|OLED|VA)$")
    keyboard_layout: str = Field(default="TKL", pattern="^(60%|75%|TKL|Full)$")
    keyboard_switch_feel: str = Field(
        default="Tactile", pattern="^(Linear|Tactile|Clicky)$"
    )
    mouse_grip: str = Field(
        default="Claw", pattern="^(Palm|Claw|Fingertip|Ambidextrous)$"
    )
    audio_preference: str = Field(
        default="Headset",
        pattern="^(Open-Back Headphones|Headset|Desktop Speakers|None)$",
    )
    webcam_mic_needed: bool = False
    ups_needed: bool = False

    # Optional tone preference
    explanation_tone: str = Field(
        default="beginner", pattern="^(beginner|enthusiast)$"
    )


class BudgetAllocation(BaseModel):
    core_pc_budget: float
    accessories_budget: float
    category_targets: Dict[str, float]


class AIReasoningPart(BaseModel):
    part_id: str
    category: PartCategory
    brand: str
    model_name: str
    price: float
    tdp_watts: int
    color: str
    dimensions_mm: Dict[str, float] = Field(default_factory=dict)
    model_3d_url: Optional[str] = None
    is_hero_3d: bool = False
    specs: Dict[str, Any] = Field(default_factory=dict)
    reasoning: str
    anchor_slot: str


class TieredBuildOption(BaseModel):
    tier_name: str  # "Best Value" | "Max Performance" | "Aesthetic / Quiet Focus"
    tagline: str
    workload_badge: str
    total_price: float
    estimated_wattage: int
    recommended_psu_wattage: int
    parts: List[AIReasoningPart]
    compatibility: CompatibilityReport
    anchor_map: Dict[str, str]


class AIGenerateResponse(BaseModel):
    session_id: uuid.UUID
    budget_allocation: BudgetAllocation
    builds: List[TieredBuildOption]
