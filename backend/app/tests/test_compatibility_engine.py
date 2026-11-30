from app.models.enums import CompatibilityStatus, PartCategory
from app.services.compatibility_engine import CompatibilityEngine, PartInput


def _base_valid_parts() -> list[PartInput]:
    return [
        PartInput(
            id="cpu-1",
            category=PartCategory.CPU,
            brand="AMD",
            model_name="Ryzen 7 7800X3D",
            tdp_watts=120,
            specs={"socket": "AM5", "ram_type": "DDR5"},
        ),
        PartInput(
            id="mobo-1",
            category=PartCategory.MOTHERBOARD,
            brand="MSI",
            model_name="MAG B650 TOMAHAWK WIFI",
            tdp_watts=35,
            specs={
                "socket": "AM5",
                "form_factor": "ATX",
                "ram_type": "DDR5",
                "ram_slots": 4,
                "max_ram_speed_mhz": 6600,
                "max_headphone_impedance_ohm": 300,
            },
        ),
        PartInput(
            id="cooler-1",
            category=PartCategory.COOLER,
            brand="Thermalright",
            model_name="Phantom Spirit 120 SE",
            dimensions_mm={"length": 125.0, "width": 110.0, "height": 154.0},
            tdp_watts=5,
            specs={
                "cooler_type": "Air",
                "height_mm": 154.0,
                "supported_sockets": ["AM5", "LGA1700"],
            },
        ),
        PartInput(
            id="ram-1",
            category=PartCategory.RAM,
            brand="G.Skill",
            model_name="Trident Z5 Neo 32GB",
            tdp_watts=10,
            specs={"ram_type": "DDR5", "speed_mhz": 6000, "modules": 2},
        ),
        PartInput(
            id="gpu-1",
            category=PartCategory.GPU,
            brand="NVIDIA",
            model_name="RTX 4070 Super FE",
            dimensions_mm={"length": 244.0, "width": 112.0, "height": 40.0},
            tdp_watts=220,
            specs={
                "pcie_8pin_required": 0,
                "12vhpwr_required": 1,
                "display_outputs": {"DisplayPort": 3, "HDMI": 1},
            },
        ),
        PartInput(
            id="psu-1",
            category=PartCategory.PSU,
            brand="Corsair",
            model_name="RM850x Shift",
            tdp_watts=0,
            specs={"wattage": 850, "pcie_8pin_count": 4, "12vhpwr_count": 1},
        ),
        PartInput(
            id="case-1",
            category=PartCategory.CASE,
            brand="NZXT",
            model_name="H5 Flow",
            tdp_watts=0,
            specs={
                "supported_motherboards": ["ATX", "Micro-ATX", "Mini-ITX"],
                "max_gpu_length_mm": 365.0,
                "max_cooler_height_mm": 165.0,
                "max_radiator_mm": 280,
                "radiator_support_mm": [120, 140, 240, 280],
            },
        ),
        PartInput(
            id="mon-1",
            category=PartCategory.MONITOR,
            brand="LG",
            model_name="27GP850-B",
            tdp_watts=48,
            specs={"inputs": ["DisplayPort", "HDMI"]},
        ),
    ]


def test_valid_build_passes() -> None:
    engine = CompatibilityEngine()
    report = engine.validate(_base_valid_parts())
    assert report.status == CompatibilityStatus.VALID
    assert report.errors == []
    assert report.collision_part_ids == []
    assert report.estimated_wattage == 120 + 35 + 5 + 10 + 220 + 35
    assert report.recommended_psu_wattage >= report.estimated_wattage


def test_cpu_mobo_socket_mismatch() -> None:
    parts = _base_valid_parts()
    parts[0] = PartInput(
        id="cpu-intel",
        category=PartCategory.CPU,
        brand="Intel",
        model_name="Core i7-14700K",
        tdp_watts=253,
        specs={"socket": "LGA1700", "ram_type": "DDR5"},
    )
    report = CompatibilityEngine().validate(parts)
    assert report.status == CompatibilityStatus.ERROR
    assert any(e.code == "CPU_MOBO_SOCKET_MISMATCH" for e in report.errors)


def test_ram_generation_and_slot_overflow() -> None:
    parts = _base_valid_parts()
    parts[3] = PartInput(
        id="ram-ddr4",
        category=PartCategory.RAM,
        brand="Corsair",
        model_name="Vengeance LPX DDR4",
        tdp_watts=8,
        specs={"ram_type": "DDR4", "speed_mhz": 3600, "modules": 6},
    )
    report = CompatibilityEngine().validate(parts)
    codes = {e.code for e in report.errors}
    assert "RAM_GENERATION_MISMATCH" in codes
    assert "RAM_SLOT_COUNT_EXCEEDED" in codes


def test_gpu_and_cooler_physical_collisions_flag_ids() -> None:
    parts = _base_valid_parts()
    parts[4] = PartInput(
        id="gpu-huge",
        category=PartCategory.GPU,
        brand="ASUS",
        model_name="Massive GPU",
        dimensions_mm={"length": 350.0, "width": 150.0, "height": 72.0},
        tdp_watts=320,
        specs={"12vhpwr_required": 1, "display_outputs": {"DisplayPort": 3}},
    )
    parts[2] = PartInput(
        id="cooler-tall",
        category=PartCategory.COOLER,
        brand="Noctua",
        model_name="NH-D15",
        dimensions_mm={"length": 161.0, "width": 150.0, "height": 165.0},
        tdp_watts=6,
        specs={"cooler_type": "Air", "height_mm": 165.0, "supported_sockets": ["AM5"]},
    )
    parts[6] = PartInput(
        id="case-itx",
        category=PartCategory.CASE,
        brand="Fractal",
        model_name="Terra ITX",
        tdp_watts=0,
        specs={
            "supported_motherboards": ["ATX"],
            "max_gpu_length_mm": 322.0,
            "max_cooler_height_mm": 77.0,
        },
    )
    report = CompatibilityEngine().validate(parts)
    assert report.status == CompatibilityStatus.ERROR
    assert "gpu-huge" in report.collision_part_ids
    assert "cooler-tall" in report.collision_part_ids
    assert "case-itx" in report.collision_part_ids


def test_radiator_clearance_violation() -> None:
    parts = _base_valid_parts()
    parts[2] = PartInput(
        id="aio-360",
        category=PartCategory.COOLER,
        brand="Corsair",
        model_name="H150i 360mm",
        tdp_watts=15,
        specs={
            "cooler_type": "AIO",
            "radiator_size_mm": 360,
            "supported_sockets": ["AM5"],
        },
    )
    report = CompatibilityEngine().validate(parts)
    assert any(e.code == "RADIATOR_CASE_CLEARANCE_COLLISION" for e in report.errors)
    assert "aio-360" in report.collision_part_ids


def test_psu_wattage_and_ups_and_headphone_checks() -> None:
    parts = _base_valid_parts()
    parts[5] = PartInput(
        id="psu-small",
        category=PartCategory.PSU,
        brand="Generic",
        model_name="400W PSU",
        tdp_watts=0,
        specs={"wattage": 400, "pcie_8pin_count": 1, "12vhpwr_count": 0},
    )
    parts.append(
        PartInput(
            id="hp-600",
            category=PartCategory.HEADPHONES,
            brand="Beyerdynamic",
            model_name="DT 990 Pro 600 Ohm",
            tdp_watts=0,
            specs={"impedance_ohm": 600},
        )
    )
    parts.append(
        PartInput(
            id="ups-small",
            category=PartCategory.UPS,
            brand="APC",
            model_name="300W UPS",
            tdp_watts=0,
            specs={"va_rating": 500, "max_watts": 300},
        )
    )
    report = CompatibilityEngine().validate(parts)
    error_codes = {e.code for e in report.errors}
    warning_codes = {w.code for w in report.warnings}
    assert "PSU_WATTAGE_INSUFFICIENT" in error_codes
    assert "PSU_12VHPWR_CONNECTORS_INSUFFICIENT" in error_codes
    assert "UPS_CAPACITY_EXCEEDED" in error_codes
    assert "HEADPHONE_IMPEDANCE_HIGH" in warning_codes
