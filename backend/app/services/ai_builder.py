"""5-stage Anti-Hallucination AI Mode Orchestration Pipeline for RigCraft 3D."""

import json
import logging
from typing import Any, Dict, List, Optional, Tuple
import uuid

import httpx
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.config import get_settings
from app.models.ai_session import AISession
from app.models.enums import CompatibilityStatus, PartCategory
from app.models.part import Part
from app.schemas.ai_builder import (
    AIGenerateResponse,
    AIQuestionnaireRequest,
    AIReasoningPart,
    BudgetAllocation,
    TieredBuildOption,
)
from app.services.compatibility_engine import (
    CompatibilityEngine,
    CompatibilityReport,
    PartInput,
)

logger = logging.getLogger(__name__)

_ANCHOR_SLOT_BY_CATEGORY: Dict[PartCategory, str] = {
    PartCategory.CASE: "scene_root_case",
    PartCategory.MOTHERBOARD: "case_mobo_standoffs",
    PartCategory.CPU: "mobo_cpu_socket",
    PartCategory.COOLER: "mobo_cooler_mount",
    PartCategory.RAM: "mobo_ram_slot_1_2",
    PartCategory.GPU: "mobo_pcie_x16_primary",
    PartCategory.STORAGE: "mobo_m2_slot_1",
    PartCategory.PSU: "case_psu_bay",
    PartCategory.FAN: "case_fan_front_1",
    PartCategory.MONITOR: "desk_monitor_center",
    PartCategory.KEYBOARD: "desk_keyboard_center",
    PartCategory.MOUSE: "desk_mouse_right",
    PartCategory.HEADPHONES: "desk_headphone_stand",
    PartCategory.SPEAKERS: "desk_speakers_lr",
    PartCategory.WEBCAM: "desk_monitor_top_webcam",
    PartCategory.UPS: "desk_floor_ups",
}


class DeterministicBudgetAllocator:
    """Allocates total budget across Core PC and Peripherals deterministically."""

    _CORE_SPLIT = {
        "tower_heavy": 0.80,
        "balanced": 0.72,
        "peripheral_heavy": 0.60,
    }

    _WORKLOAD_WEIGHTS: Dict[str, Dict[PartCategory, float]] = {
        "gaming": {
            PartCategory.GPU: 0.40,
            PartCategory.CPU: 0.20,
            PartCategory.MOTHERBOARD: 0.12,
            PartCategory.RAM: 0.08,
            PartCategory.STORAGE: 0.07,
            PartCategory.PSU: 0.06,
            PartCategory.CASE: 0.05,
            PartCategory.COOLER: 0.02,
        },
        "editing_3d": {
            PartCategory.GPU: 0.30,
            PartCategory.CPU: 0.28,
            PartCategory.MOTHERBOARD: 0.12,
            PartCategory.RAM: 0.12,
            PartCategory.STORAGE: 0.07,
            PartCategory.PSU: 0.05,
            PartCategory.CASE: 0.04,
            PartCategory.COOLER: 0.02,
        },
        "dev_ai": {
            PartCategory.GPU: 0.34,
            PartCategory.CPU: 0.25,
            PartCategory.MOTHERBOARD: 0.12,
            PartCategory.RAM: 0.12,
            PartCategory.STORAGE: 0.07,
            PartCategory.PSU: 0.05,
            PartCategory.CASE: 0.03,
            PartCategory.COOLER: 0.02,
        },
        "productivity": {
            PartCategory.CPU: 0.28,
            PartCategory.GPU: 0.22,
            PartCategory.MOTHERBOARD: 0.14,
            PartCategory.RAM: 0.12,
            PartCategory.STORAGE: 0.10,
            PartCategory.PSU: 0.06,
            PartCategory.CASE: 0.05,
            PartCategory.COOLER: 0.03,
        },
    }

    def allocate(self, req: AIQuestionnaireRequest) -> BudgetAllocation:
        core_ratio = self._CORE_SPLIT.get(req.budget_split_preference, 0.72)
        core_budget = round(req.total_budget * core_ratio, 2)
        acc_budget = round(req.total_budget - core_budget, 2)

        weights = self._WORKLOAD_WEIGHTS.get(
            req.primary_workload, self._WORKLOAD_WEIGHTS["gaming"]
        )
        targets: Dict[str, float] = {
            cat.value: round(core_budget * w, 2) for cat, w in weights.items()
        }

        # Allocate accessories budget among requested peripherals
        acc_weights: Dict[PartCategory, float] = {
            PartCategory.MONITOR: 0.50,
            PartCategory.KEYBOARD: 0.18,
            PartCategory.MOUSE: 0.12,
        }
        if req.audio_preference == "Desktop Speakers":
            acc_weights[PartCategory.SPEAKERS] = 0.12
        elif req.audio_preference != "None":
            acc_weights[PartCategory.HEADPHONES] = 0.12
        if req.webcam_mic_needed:
            acc_weights[PartCategory.WEBCAM] = 0.05
        if req.ups_needed:
            acc_weights[PartCategory.UPS] = 0.08

        w_sum = sum(acc_weights.values()) or 1.0
        for cat, w in acc_weights.items():
            targets[cat.value] = round(acc_budget * (w / w_sum), 2)

        return BudgetAllocation(
            core_pc_budget=core_budget,
            accessories_budget=acc_budget,
            category_targets=targets,
        )


def _best_price(part: Part) -> float:
    in_stock = [
        float(rp.price) for rp in (part.retailer_prices or []) if rp.in_stock
    ]
    return min(in_stock) if in_stock else float(part.msrp)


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


class AIBuilderService:
    """Orchestrates the 5-stage hallucination-free PC & desk build pipeline."""

    def __init__(self) -> None:
        self._allocator = DeterministicBudgetAllocator()
        self._compat = CompatibilityEngine()

    async def generate_builds(
        self,
        req: AIQuestionnaireRequest,
        db: AsyncSession,
        user_id: Optional[uuid.UUID] = None,
    ) -> AIGenerateResponse:
        # Stage 2: Deterministic Budget Allocation
        allocation = self._allocator.allocate(req)

        # Stage 3: Database Candidate Retrieval (RAG)
        candidates = await self._retrieve_candidates(req, allocation, db)
        part_lookup: Dict[str, Part] = {
            str(p.id): p for plist in candidates.values() for p in plist
        }

        # Stage 4: LLM Structured Selection (or deterministic fallback)
        raw_tiers = await self._select_with_llm_or_fallback(
            req, allocation, candidates
        )

        # Stage 5: Compatibility Gatekeeper + Auto-Swap Repair
        validated_tiers: List[TieredBuildOption] = []
        for tier_def in raw_tiers:
            repaired = self._gatekeeper_repair(
                tier_def["part_ids"], candidates, part_lookup
            )
            option = self._build_tier_option(
                tier_name=tier_def["tier_name"],
                tagline=tier_def["tagline"],
                req=req,
                part_ids=repaired,
                reasonings=tier_def["reasonings"],
                part_lookup=part_lookup,
            )
            validated_tiers.append(option)

        session_record = AISession(
            id=uuid.uuid4(),
            user_id=user_id,
            answers_json=req.model_dump(),
            generated_build_ids=[t.tier_name for t in validated_tiers],
            ai_explanations={
                t.tier_name: [
                    {"part_id": p.part_id, "reasoning": p.reasoning}
                    for p in t.parts
                ]
                for t in validated_tiers
            },
        )
        db.add(session_record)
        await db.commit()

        return AIGenerateResponse(
            session_id=session_record.id,
            budget_allocation=allocation,
            builds=validated_tiers,
        )

    async def _retrieve_candidates(
        self,
        req: AIQuestionnaireRequest,
        allocation: BudgetAllocation,
        db: AsyncSession,
    ) -> Dict[PartCategory, List[Part]]:
        res = await db.execute(
            select(Part).options(selectinload(Part.retailer_prices))
        )
        all_parts = list(res.scalars().all())

        by_cat: Dict[PartCategory, List[Part]] = {}
        for p in all_parts:
            by_cat.setdefault(p.category, []).append(p)

        candidates: Dict[PartCategory, List[Part]] = {}
        for cat_name, target_price in allocation.category_targets.items():
            cat = PartCategory(cat_name)
            pool = by_cat.get(cat, [])
            if not pool:
                continue

            # Filter out out-of-stock if any in-stock exist
            in_stock_pool = [
                p
                for p in pool
                if not p.retailer_prices
                or any(rp.in_stock for rp in p.retailer_prices)
            ]
            effective = in_stock_pool or pool

            # Rank by closeness to target budget + aesthetic/brand preference
            def score(p: Part) -> Tuple[int, float]:
                price_diff = abs(_best_price(p) - target_price)
                brand_pref = req.brand_preferences.get(cat.value, "").lower()
                brand_bonus = 0 if (brand_pref and brand_pref in p.brand.lower()) else 1
                return (brand_bonus, price_diff)

            ranked = sorted(effective, key=score)[:5]
            candidates[cat] = ranked

        return candidates

    async def _select_with_llm_or_fallback(
        self,
        req: AIQuestionnaireRequest,
        allocation: BudgetAllocation,
        candidates: Dict[PartCategory, List[Part]],
    ) -> List[Dict[str, Any]]:
        settings = get_settings()
        if settings.GEMINI_API_KEY:
            try:
                llm_res = await self._call_gemini_structured(
                    settings.GEMINI_API_KEY, req, allocation, candidates
                )
                if llm_res:
                    return llm_res
            except Exception as exc:
                logger.warning("Gemini selection failed, using fallback: %s", exc)

        return self._deterministic_tier_selection(req, allocation, candidates)

    async def _call_gemini_structured(
        self,
        api_key: str,
        req: AIQuestionnaireRequest,
        allocation: BudgetAllocation,
        candidates: Dict[PartCategory, List[Part]],
    ) -> Optional[List[Dict[str, Any]]]:
        candidate_summary = {
            cat.value: [
                {
                    "id": str(p.id),
                    "brand": p.brand,
                    "model_name": p.model_name,
                    "price": _best_price(p),
                    "color": p.color,
                    "tdp_watts": p.tdp_watts,
                    "specs": p.specs,
                }
                for p in plist
            ]
            for cat, plist in candidates.items()
        }

        tone = (
            "concise, beginner-friendly plain English"
            if req.explanation_tone == "beginner"
            else "detailed enthusiast technical breakdown"
        )
        prompt = (
            "You are RigCraft 3D's PC Architect. Select ONLY from the provided "
            "candidate IDs (never invent SKUs or prices). Return JSON with a "
            "'tiers' array of 3 builds: 'Best Value', 'Max Performance', and "
            "'Aesthetic / Quiet Focus'. Each tier must have: tier_name, tagline, "
            "part_ids (array of UUID strings, one per category), and reasonings "
            f"(map of part_id -> {tone} reasoning).\n\n"
            f"User profile: {json.dumps(req.model_dump())}\n"
            f"Budget targets: {json.dumps(allocation.model_dump())}\n"
            f"Candidates: {json.dumps(candidate_summary)}"
        )

        url = (
            "https://generativelanguage.googleapis.com/v1beta/models/"
            f"gemini-2.0-flash:generateContent?key={api_key}"
        )
        body = {
            "contents": [{"parts": [{"text": prompt}]}],
            "generationConfig": {"responseMimeType": "application/json"},
        }
        async with httpx.AsyncClient(timeout=20.0) as client:
            resp = await client.post(url, json=body)
            resp.raise_for_status()
            data = resp.json()

        text = data["candidates"][0]["content"]["parts"][0]["text"]
        parsed = json.loads(text)
        tiers = parsed.get("tiers", [])
        valid_ids = {str(p.id) for plist in candidates.values() for p in plist}
        cleaned: List[Dict[str, Any]] = []
        for t in tiers[:3]:
            pids = [pid for pid in t.get("part_ids", []) if pid in valid_ids]
            if pids:
                cleaned.append(
                    {
                        "tier_name": t.get("tier_name", "Custom Tier"),
                        "tagline": t.get("tagline", "AI-curated build"),
                        "part_ids": pids,
                        "reasonings": t.get("reasonings", {}),
                    }
                )
        return cleaned if len(cleaned) == 3 else None

    def _deterministic_tier_selection(
        self,
        req: AIQuestionnaireRequest,
        allocation: BudgetAllocation,
        candidates: Dict[PartCategory, List[Part]],
    ) -> List[Dict[str, Any]]:
        def pick_tier(strategy: str) -> Dict[str, Any]:
            chosen_ids: List[str] = []
            reasonings: Dict[str, str] = {}
            for cat, pool in candidates.items():
                if not pool:
                    continue
                target = allocation.category_targets.get(cat.value, 200.0)
                if strategy == "value":
                    picked = min(pool, key=lambda p: abs(_best_price(p) - target * 0.85))
                elif strategy == "performance":
                    picked = max(
                        pool,
                        key=lambda p: (
                            int(p.specs.get("gaming_tier", 0)),
                            _best_price(p),
                        ),
                    )
                else:  # aesthetic / quiet
                    want_white = req.color_theme == "All-White"
                    picked = min(
                        pool,
                        key=lambda p: (
                            0 if (want_white and p.color.lower() == "white") else 1,
                            float(p.specs.get("noise_dba", 30.0)),
                            abs(_best_price(p) - target),
                        ),
                    )
                pid = str(picked.id)
                chosen_ids.append(pid)
                reasonings[pid] = self._build_reasoning(picked, req, strategy)
            return {"part_ids": chosen_ids, "reasonings": reasonings}

        v = pick_tier("value")
        p = pick_tier("performance")
        a = pick_tier("aesthetic")
        return [
            {
                "tier_name": "Best Value",
                "tagline": "Optimal price-to-performance within your target budget",
                **v,
            },
            {
                "tier_name": "Max Performance",
                "tagline": f"Maximized frame rates & compute for {req.target_resolution}",
                **p,
            },
            {
                "tier_name": "Aesthetic / Quiet Focus",
                "tagline": f"{req.color_theme} synergy with low-noise acoustics",
                **a,
            },
        ]

    @staticmethod
    def _build_reasoning(part: Part, req: AIQuestionnaireRequest, strategy: str) -> str:
        price = _best_price(part)
        if req.explanation_tone == "enthusiast":
            return (
                f"Selected {part.brand} {part.model_name} (${price:,.2f}, "
                f"{part.tdp_watts}W TDP) for {strategy} tier alignment with "
                f"{req.primary_workload} at {req.target_resolution}."
            )
        return (
            f"Chosen for great {strategy} balance in your {req.primary_workload} "
            f"setup at ${price:,.2f}."
        )

    def _gatekeeper_repair(
        self,
        part_ids: List[str],
        candidates: Dict[PartCategory, List[Part]],
        part_lookup: Dict[str, Part],
    ) -> List[str]:
        """Run CompatibilityEngine and swap conflicting parts up to 3 passes."""
        current_ids = list(part_ids)
        for _ in range(3):
            inputs = [
                _part_to_input(part_lookup[pid])
                for pid in current_ids
                if pid in part_lookup
            ]
            report = self._compat.validate(inputs, strict_mode=False)
            if report.status != CompatibilityStatus.ERROR:
                return current_ids

            # Attempt to swap any part referenced in the first error
            first_err = report.errors[0]
            swapped = False
            for bad_id in first_err.part_ids:
                bad_part = part_lookup.get(bad_id)
                if not bad_part:
                    continue
                for alt in candidates.get(bad_part.category, []):
                    alt_id = str(alt.id)
                    if alt_id == bad_id:
                        continue
                    trial_ids = [
                        alt_id if pid == bad_id else pid for pid in current_ids
                    ]
                    trial_inputs = [
                        _part_to_input(part_lookup[pid])
                        for pid in trial_ids
                        if pid in part_lookup
                    ]
                    trial_report = self._compat.validate(
                        trial_inputs, strict_mode=False
                    )
                    if len(trial_report.errors) < len(report.errors):
                        current_ids = trial_ids
                        swapped = True
                        break
                if swapped:
                    break
            if not swapped:
                break
        return current_ids

    def _build_tier_option(
        self,
        tier_name: str,
        tagline: str,
        req: AIQuestionnaireRequest,
        part_ids: List[str],
        reasonings: Dict[str, str],
        part_lookup: Dict[str, Part],
    ) -> TieredBuildOption:
        parts = [part_lookup[pid] for pid in part_ids if pid in part_lookup]
        inputs = [_part_to_input(p) for p in parts]
        compat_report: CompatibilityReport = self._compat.validate(
            inputs, strict_mode=False
        )

        reasoning_parts: List[AIReasoningPart] = []
        anchor_map: Dict[str, str] = {}
        total_price = 0.0
        for p in parts:
            pid = str(p.id)
            price = _best_price(p)
            total_price += price
            slot = _ANCHOR_SLOT_BY_CATEGORY.get(p.category, "desk_extra")
            anchor_map[pid] = slot
            reasoning_parts.append(
                AIReasoningPart(
                    part_id=pid,
                    category=p.category,
                    brand=p.brand,
                    model_name=p.model_name,
                    price=price,
                    tdp_watts=p.tdp_watts,
                    color=p.color,
                    dimensions_mm=p.dimensions_mm or {},
                    model_3d_url=p.model_3d_url,
                    is_hero_3d=p.is_hero_3d,
                    specs=p.specs or {},
                    reasoning=reasonings.get(
                        pid, f"Selected {p.brand} {p.model_name} for optimal fit."
                    ),
                    anchor_slot=slot,
                )
            )

        return TieredBuildOption(
            tier_name=tier_name,
            tagline=tagline,
            workload_badge=f"{req.primary_workload.upper()} • {req.target_resolution} {req.target_fps}FPS",
            total_price=round(total_price, 2),
            estimated_wattage=compat_report.estimated_wattage,
            recommended_psu_wattage=compat_report.recommended_psu_wattage,
            parts=reasoning_parts,
            compatibility=compat_report,
            anchor_map=anchor_map,
        )
