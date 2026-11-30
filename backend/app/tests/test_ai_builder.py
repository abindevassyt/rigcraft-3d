from decimal import Decimal
import uuid
from unittest.mock import AsyncMock, MagicMock, patch

from fastapi.testclient import TestClient

from app.database import get_db
from app.main import app
from app.models.enums import CompatibilityStatus, PartCategory
from app.models.part import Part, RetailerPrice
from app.schemas.ai_builder import AIQuestionnaireRequest
from app.services.ai_builder import AIBuilderService, DeterministicBudgetAllocator


def _part(
    cat: PartCategory,
    brand: str,
    model_name: str,
    price: float,
    tdp: int,
    specs: dict,
    dims: dict | None = None,
) -> Part:
    pid = uuid.uuid4()
    p = Part(
        id=pid,
        category=cat,
        brand=brand,
        model_name=model_name,
        release_year=2024,
        msrp=Decimal(str(price)),
        dimensions_mm=dims or {"length": 100.0, "width": 50.0, "height": 20.0},
        weight_g=500,
        tdp_watts=tdp,
        color="Black",
        is_hero_3d=False,
        specs=specs,
    )
    p.retailer_prices = [
        RetailerPrice(
            id=uuid.uuid4(),
            part_id=pid,
            retailer_name="Amazon US",
            region="US",
            currency="USD",
            price=Decimal(str(price)),
            in_stock=True,
        )
    ]
    return p


def test_budget_allocator_splits_core_and_accessories() -> None:
    allocator = DeterministicBudgetAllocator()
    req = AIQuestionnaireRequest(
        total_budget=2500.0,
        budget_split_preference="tower_heavy",
        primary_workload="gaming",
        ups_needed=True,
        webcam_mic_needed=True,
    )
    alloc = allocator.allocate(req)
    assert alloc.core_pc_budget == 2000.0
    assert alloc.accessories_budget == 500.0
    assert alloc.category_targets["GPU"] > alloc.category_targets["CPU"]
    assert "UPS" in alloc.category_targets
    assert "Webcam" in alloc.category_targets


def test_gatekeeper_auto_swaps_incompatible_motherboard() -> None:
    service = AIBuilderService()
    cpu_am5 = _part(
        PartCategory.CPU, "AMD", "7800X3D", 449.0, 120, {"socket": "AM5", "ram_type": "DDR5"}
    )
    mobo_lga = _part(
        PartCategory.MOTHERBOARD, "MSI", "Z790", 259.0, 40, {"socket": "LGA1700", "ram_type": "DDR5", "ram_slots": 4}
    )
    mobo_am5 = _part(
        PartCategory.MOTHERBOARD, "MSI", "B650", 219.0, 35, {"socket": "AM5", "ram_type": "DDR5", "ram_slots": 4}
    )
    ram = _part(
        PartCategory.RAM, "G.Skill", "32GB", 114.0, 10, {"ram_type": "DDR5", "modules": 2, "speed_mhz": 6000}
    )
    candidates = {
        PartCategory.CPU: [cpu_am5],
        PartCategory.MOTHERBOARD: [mobo_lga, mobo_am5],
        PartCategory.RAM: [ram],
    }
    lookup = {str(p.id): p for plist in candidates.values() for p in plist}

    repaired = service._gatekeeper_repair(
        [str(cpu_am5.id), str(mobo_lga.id), str(ram.id)],
        candidates,
        lookup,
    )
    assert str(mobo_am5.id) in repaired
    assert str(mobo_lga.id) not in repaired


def test_ai_generate_endpoint_returns_three_valid_tiers() -> None:
    seed_pool = [
        _part(PartCategory.CPU, "AMD", "Ryzen 7 7800X3D", 449.0, 120, {"socket": "AM5", "ram_type": "DDR5", "gaming_tier": 96}),
        _part(PartCategory.MOTHERBOARD, "MSI", "B650 Tomahawk", 219.0, 35, {"socket": "AM5", "form_factor": "ATX", "ram_type": "DDR5", "ram_slots": 4}),
        _part(PartCategory.COOLER, "Thermalright", "Phantom Spirit", 35.0, 5, {"cooler_type": "Air", "height_mm": 154.0, "supported_sockets": ["AM5"]}, {"length": 125.0, "width": 110.0, "height": 154.0}),
        _part(PartCategory.RAM, "G.Skill", "Trident Z5 32GB", 114.0, 10, {"ram_type": "DDR5", "modules": 2, "speed_mhz": 6000}),
        _part(PartCategory.GPU, "NVIDIA", "RTX 4070 Super", 599.0, 220, {"12vhpwr_required": 1, "display_outputs": {"DisplayPort": 3}, "gaming_tier": 88}, {"length": 244.0, "width": 112.0, "height": 40.0}),
        _part(PartCategory.STORAGE, "Samsung", "990 Pro 2TB", 169.0, 7, {"interface": "NVMe"}),
        _part(PartCategory.PSU, "Corsair", "RM850x", 159.0, 0, {"wattage": 850, "pcie_8pin_count": 4, "12vhpwr_count": 1}),
        _part(PartCategory.CASE, "NZXT", "H5 Flow", 94.0, 0, {"supported_motherboards": ["ATX"], "max_gpu_length_mm": 365.0, "max_cooler_height_mm": 165.0}),
        _part(PartCategory.MONITOR, "LG", "27GP850-B", 349.0, 48, {"inputs": ["DisplayPort", "HDMI"]}),
        _part(PartCategory.KEYBOARD, "Keychron", "Q1 Pro", 199.0, 2, {"layout": "75%"}),
        _part(PartCategory.MOUSE, "Logitech", "GPX 2", 159.0, 1, {"sensor_dpi": 32000}),
        _part(PartCategory.HEADPHONES, "HyperX", "Cloud III", 169.0, 2, {"impedance_ohm": 64}),
    ]

    mock_scalars = MagicMock()
    mock_scalars.all.return_value = seed_pool
    mock_result = MagicMock()
    mock_result.scalars.return_value = mock_scalars

    mock_db = AsyncMock()
    mock_db.execute.return_value = mock_result
    mock_db.add = MagicMock()
    mock_db.commit = AsyncMock()

    async def override_get_db():
        yield mock_db

    app.dependency_overrides[get_db] = override_get_db
    try:
        with patch("app.middleware.rate_limit.get_redis") as mock_get_redis:
            mock_redis = MagicMock()
            mock_redis.incr = AsyncMock(return_value=1)
            mock_redis.expire = AsyncMock()
            mock_get_redis.return_value = mock_redis

            client = TestClient(app)
            resp = client.post(
                "/api/v1/ai/generate",
                json=AIQuestionnaireRequest().model_dump(),
            )
        assert resp.status_code == 200
        data = resp.json()
        assert len(data["builds"]) == 3
        for tier in data["builds"]:
            assert tier["compatibility"]["status"] != CompatibilityStatus.ERROR.value
            assert len(tier["anchor_map"]) == len(tier["parts"])
    finally:
        app.dependency_overrides.clear()
