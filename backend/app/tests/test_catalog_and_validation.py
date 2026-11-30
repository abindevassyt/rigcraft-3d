from decimal import Decimal
import uuid
from unittest.mock import AsyncMock, MagicMock

from fastapi.testclient import TestClient

from app.database import get_db
from app.main import app
from app.models.enums import PartCategory
from app.models.part import Part, RetailerPrice
from app.services.bottleneck_estimator import BottleneckEstimator
from app.services.compatibility_engine import PartInput


def _make_orm_part(
    *,
    category: PartCategory,
    brand: str,
    model_name: str,
    msrp: float,
    tdp_watts: int,
    specs: dict,
    dimensions_mm: dict | None = None,
) -> Part:
    pid = uuid.uuid4()
    part = Part(
        id=pid,
        category=category,
        brand=brand,
        model_name=model_name,
        release_year=2024,
        msrp=Decimal(str(msrp)),
        dimensions_mm=dimensions_mm or {"length": 100.0, "width": 50.0, "height": 20.0},
        weight_g=500,
        tdp_watts=tdp_watts,
        color="Black",
        is_hero_3d=False,
        specs=specs,
    )
    part.retailer_prices = [
        RetailerPrice(
            id=uuid.uuid4(),
            part_id=pid,
            retailer_name="Amazon US",
            region="US",
            currency="USD",
            price=Decimal(str(msrp)),
            in_stock=True,
        )
    ]
    return part


def test_bottleneck_estimator_balanced_and_imbalanced() -> None:
    estimator = BottleneckEstimator()
    cpu = PartInput(
        id="c1",
        category=PartCategory.CPU,
        brand="AMD",
        model_name="Ryzen 7 7800X3D",
        specs={"gaming_tier": 96},
    )
    gpu = PartInput(
        id="g1",
        category=PartCategory.GPU,
        brand="NVIDIA",
        model_name="RTX 4070 Super",
        specs={"gaming_tier": 88},
    )
    report = estimator.estimate(cpu, gpu)
    assert len(report.resolutions) == 3
    by_res = {r.resolution: r for r in report.resolutions}
    assert by_res["1440p"].limiting_component == "Balanced"

    weak_cpu = PartInput(
        id="c2",
        category=PartCategory.CPU,
        brand="Intel",
        model_name="Core i3",
        specs={"gaming_tier": 50},
    )
    gpu_4090 = PartInput(
        id="g2",
        category=PartCategory.GPU,
        brand="NVIDIA",
        model_name="RTX 4090",
        specs={"gaming_tier": 100},
    )
    imbalanced = estimator.estimate(weak_cpu, gpu_4090)
    assert imbalanced.resolutions[0].limiting_component == "CPU"


def test_compare_parts_rejects_more_than_four_ids() -> None:
    client = TestClient(app)
    ids = "&".join(f"ids={uuid.uuid4()}" for _ in range(5))
    resp = client.get(f"/api/v1/parts/compare?{ids}")
    assert resp.status_code == 400


def test_compare_parts_returns_spec_matrix() -> None:
    p1 = _make_orm_part(
        category=PartCategory.CPU,
        brand="AMD",
        model_name="Ryzen 7 7800X3D",
        msrp=449.0,
        tdp_watts=120,
        specs={"socket": "AM5", "cores": 8},
    )
    p2 = _make_orm_part(
        category=PartCategory.CPU,
        brand="Intel",
        model_name="Core i7-14700K",
        msrp=409.0,
        tdp_watts=253,
        specs={"socket": "LGA1700", "cores": 20},
    )

    mock_scalars = MagicMock()
    mock_scalars.all.return_value = [p1, p2]
    mock_result = MagicMock()
    mock_result.scalars.return_value = mock_scalars

    mock_db = AsyncMock()
    mock_db.execute.return_value = mock_result

    async def override_get_db():
        yield mock_db

    app.dependency_overrides[get_db] = override_get_db
    try:
        client = TestClient(app)
        resp = client.get(f"/api/v1/parts/compare?ids={p1.id}&ids={p2.id}")
        assert resp.status_code == 200
        data = resp.json()
        assert len(data["parts"]) == 2
        attrs = {row["attribute"]: row["values"] for row in data["matrix"]}
        assert attrs["socket"][str(p1.id)] == "AM5"
        assert attrs["cores"][str(p2.id)] == 20
    finally:
        app.dependency_overrides.clear()


def test_validate_draft_build_returns_wattage_bottleneck_and_price() -> None:
    cpu = _make_orm_part(
        category=PartCategory.CPU,
        brand="AMD",
        model_name="Ryzen 7 7800X3D",
        msrp=449.0,
        tdp_watts=120,
        specs={"socket": "AM5", "ram_type": "DDR5", "gaming_tier": 96},
    )
    gpu = _make_orm_part(
        category=PartCategory.GPU,
        brand="NVIDIA",
        model_name="RTX 4070 Super",
        msrp=599.0,
        tdp_watts=220,
        specs={"gaming_tier": 88, "12vhpwr_required": 1},
    )
    psu = _make_orm_part(
        category=PartCategory.PSU,
        brand="Corsair",
        model_name="RM850x",
        msrp=159.0,
        tdp_watts=0,
        specs={"wattage": 850, "pcie_8pin_count": 4, "12vhpwr_count": 1},
    )

    mock_scalars = MagicMock()
    mock_scalars.all.return_value = [cpu, gpu, psu]
    mock_result = MagicMock()
    mock_result.scalars.return_value = mock_scalars

    mock_db = AsyncMock()
    mock_db.execute.return_value = mock_result

    async def override_get_db():
        yield mock_db

    app.dependency_overrides[get_db] = override_get_db
    try:
        client = TestClient(app)
        resp = client.post(
            "/api/v1/builds/validate",
            json={
                "part_ids": [str(cpu.id), str(gpu.id), str(psu.id)],
                "headroom_buffer": 0.25,
                "strict_mode": True,
            },
        )
        assert resp.status_code == 200
        data = resp.json()
        assert data["compatibility"]["status"] == "VALID"
        assert data["estimated_wattage"] == 120 + 220 + 35
        assert data["total_price"] == 1207.0
        assert len(data["bottleneck"]["resolutions"]) == 3
    finally:
        app.dependency_overrides.clear()
