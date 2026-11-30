"""Deterministic, rule-based Compatibility & Power Engine for RigCraft 3D."""

from math import ceil
from typing import Any, Dict, List, Optional

from pydantic import BaseModel, Field

from app.models.enums import CompatibilityStatus, PartCategory


class PartInput(BaseModel):
    """Normalized part payload accepted by the compatibility engine."""

    id: str
    category: PartCategory
    brand: str
    model_name: str
    dimensions_mm: Dict[str, float] = Field(default_factory=dict)
    tdp_watts: int = 0
    specs: Dict[str, Any] = Field(default_factory=dict)


class CompatibilityIssue(BaseModel):
    """Structured error or warning returned by the engine."""

    code: str
    severity: str  # "ERROR" | "WARNING"
    message: str
    part_ids: List[str] = Field(default_factory=list)


class CompatibilityReport(BaseModel):
    """Complete deterministic validation report for a build."""

    status: CompatibilityStatus
    errors: List[CompatibilityIssue] = Field(default_factory=list)
    warnings: List[CompatibilityIssue] = Field(default_factory=list)
    collision_part_ids: List[str] = Field(default_factory=list)
    estimated_wattage: int = 0
    recommended_psu_wattage: int = 0
    total_system_plus_monitor_watts: int = 0
    headroom_percent: int = 25


class CompatibilityEngine:
    """Validates electrical, mechanical, thermal, and peripheral compatibility."""

    BASE_SYSTEM_OVERHEAD_WATTS = 35

    def validate(
        self,
        parts: List[PartInput],
        headroom_buffer: float = 0.25,
        strict_mode: bool = True,
    ) -> CompatibilityReport:
        errors: List[CompatibilityIssue] = []
        warnings: List[CompatibilityIssue] = []
        collision_ids: set[str] = set()

        by_cat: Dict[PartCategory, List[PartInput]] = {}
        for part in parts:
            by_cat.setdefault(part.category, []).append(part)

        cpu = self._first(by_cat, PartCategory.CPU)
        mobo = self._first(by_cat, PartCategory.MOTHERBOARD)
        cooler = self._first(by_cat, PartCategory.COOLER)
        rams = by_cat.get(PartCategory.RAM, [])
        gpus = by_cat.get(PartCategory.GPU, [])
        psu = self._first(by_cat, PartCategory.PSU)
        case = self._first(by_cat, PartCategory.CASE)
        monitors = by_cat.get(PartCategory.MONITOR, [])
        headphones = by_cat.get(PartCategory.HEADPHONES, [])
        ups = self._first(by_cat, PartCategory.UPS)

        self._check_cpu_mobo_cooler(cpu, mobo, cooler, errors, warnings)
        self._check_ram(rams, mobo, cpu, errors, warnings)
        self._check_physical_clearances(
            mobo, gpus, cooler, case, errors, collision_ids
        )

        internal_parts = [
            p
            for p in parts
            if p.category
            not in {
                PartCategory.MONITOR,
                PartCategory.KEYBOARD,
                PartCategory.MOUSE,
                PartCategory.HEADPHONES,
                PartCategory.SPEAKERS,
                PartCategory.WEBCAM,
                PartCategory.UPS,
            }
        ]
        peak_tdp = sum(max(p.tdp_watts, 0) for p in internal_parts)
        if internal_parts:
            peak_tdp += self.BASE_SYSTEM_OVERHEAD_WATTS

        recommended_psu = int(ceil(peak_tdp * (1.0 + headroom_buffer)))

        self._check_psu(
            psu,
            gpus,
            peak_tdp,
            recommended_psu,
            strict_mode,
            errors,
            warnings,
        )

        monitor_watts = sum(max(m.tdp_watts, 0) for m in monitors)
        total_with_monitors = peak_tdp + monitor_watts

        self._check_accessories(
            gpus,
            monitors,
            headphones,
            mobo,
            ups,
            total_with_monitors,
            errors,
            warnings,
        )

        if errors:
            status = CompatibilityStatus.ERROR
        elif warnings:
            status = CompatibilityStatus.WARNING
        else:
            status = CompatibilityStatus.VALID

        return CompatibilityReport(
            status=status,
            errors=errors,
            warnings=warnings,
            collision_part_ids=sorted(collision_ids),
            estimated_wattage=peak_tdp,
            recommended_psu_wattage=recommended_psu,
            total_system_plus_monitor_watts=total_with_monitors,
            headroom_percent=int(round(headroom_buffer * 100)),
        )

    @staticmethod
    def _first(
        by_cat: Dict[PartCategory, List[PartInput]], cat: PartCategory
    ) -> Optional[PartInput]:
        items = by_cat.get(cat)
        return items[0] if items else None

    @staticmethod
    def _check_cpu_mobo_cooler(
        cpu: Optional[PartInput],
        mobo: Optional[PartInput],
        cooler: Optional[PartInput],
        errors: List[CompatibilityIssue],
        warnings: List[CompatibilityIssue],
    ) -> None:
        if cpu and mobo:
            cpu_socket = cpu.specs.get("socket")
            mobo_socket = mobo.specs.get("socket")
            if cpu_socket and mobo_socket and cpu_socket != mobo_socket:
                errors.append(
                    CompatibilityIssue(
                        code="CPU_MOBO_SOCKET_MISMATCH",
                        severity="ERROR",
                        message=(
                            f"CPU {cpu.brand} {cpu.model_name} ({cpu_socket}) is "
                            f"incompatible with Motherboard {mobo.brand} {mobo.model_name} ({mobo_socket})."
                        ),
                        part_ids=[cpu.id, mobo.id],
                    )
                )
            bios_notes = mobo.specs.get("bios_warning_for_generations", [])
            if bios_notes:
                warnings.append(
                    CompatibilityIssue(
                        code="MOBO_BIOS_UPDATE_POSSIBLE",
                        severity="WARNING",
                        message=str(bios_notes[0]),
                        part_ids=[cpu.id, mobo.id],
                    )
                )

        if cpu and cooler:
            supported = cooler.specs.get("supported_sockets", [])
            cpu_socket = cpu.specs.get("socket")
            if supported and cpu_socket and cpu_socket not in supported:
                errors.append(
                    CompatibilityIssue(
                        code="COOLER_SOCKET_UNSUPPORTED",
                        severity="ERROR",
                        message=(
                            f"Cooler {cooler.brand} {cooler.model_name} does not "
                            f"support CPU socket {cpu_socket}."
                        ),
                        part_ids=[cpu.id, cooler.id],
                    )
                )

    @staticmethod
    def _check_ram(
        rams: List[PartInput],
        mobo: Optional[PartInput],
        cpu: Optional[PartInput],
        errors: List[CompatibilityIssue],
        warnings: List[CompatibilityIssue],
    ) -> None:
        if not rams:
            return

        total_modules = sum(int(r.specs.get("modules", 1)) for r in rams)

        if mobo:
            mobo_ram_type = mobo.specs.get("ram_type")
            mobo_slots = int(mobo.specs.get("ram_slots", 4))
            mobo_max_speed = int(mobo.specs.get("max_ram_speed_mhz", 99999))

            if total_modules > mobo_slots:
                errors.append(
                    CompatibilityIssue(
                        code="RAM_SLOT_COUNT_EXCEEDED",
                        severity="ERROR",
                        message=(
                            f"Selected RAM requires {total_modules} DIMM slots, "
                            f"but {mobo.model_name} only has {mobo_slots}."
                        ),
                        part_ids=[mobo.id] + [r.id for r in rams],
                    )
                )

            for ram in rams:
                ram_type = ram.specs.get("ram_type")
                if mobo_ram_type and ram_type and ram_type != mobo_ram_type:
                    errors.append(
                        CompatibilityIssue(
                            code="RAM_GENERATION_MISMATCH",
                            severity="ERROR",
                            message=(
                                f"{ram.model_name} ({ram_type}) is incompatible with "
                                f"{mobo.model_name} ({mobo_ram_type})."
                            ),
                            part_ids=[ram.id, mobo.id],
                        )
                    )
                ram_speed = int(ram.specs.get("speed_mhz", 0))
                if ram_speed > mobo_max_speed:
                    warnings.append(
                        CompatibilityIssue(
                            code="RAM_SPEED_EXCEEDS_MOBO_MAX",
                            severity="WARNING",
                            message=(
                                f"{ram.model_name} ({ram_speed} MHz) exceeds "
                                f"{mobo.model_name} rated max ({mobo_max_speed} MHz) "
                                "and will downclock."
                            ),
                            part_ids=[ram.id, mobo.id],
                        )
                    )

        if cpu:
            cpu_supported = cpu.specs.get("supported_ram_types") or (
                [cpu.specs["ram_type"]] if cpu.specs.get("ram_type") else []
            )
            for ram in rams:
                ram_type = ram.specs.get("ram_type")
                if cpu_supported and ram_type and ram_type not in cpu_supported:
                    errors.append(
                        CompatibilityIssue(
                            code="RAM_CPU_UNSUPPORTED",
                            severity="ERROR",
                            message=(
                                f"{cpu.model_name} does not support {ram_type} memory."
                            ),
                            part_ids=[cpu.id, ram.id],
                        )
                    )

    @staticmethod
    def _check_physical_clearances(
        mobo: Optional[PartInput],
        gpus: List[PartInput],
        cooler: Optional[PartInput],
        case: Optional[PartInput],
        errors: List[CompatibilityIssue],
        collision_ids: set[str],
    ) -> None:
        if not case:
            return

        if mobo:
            mobo_ff = mobo.specs.get("form_factor")
            supported_ff = case.specs.get("supported_motherboards", [])
            if mobo_ff and supported_ff and mobo_ff not in supported_ff:
                errors.append(
                    CompatibilityIssue(
                        code="CASE_MOBO_FORM_FACTOR_MISMATCH",
                        severity="ERROR",
                        message=(
                            f"Case {case.model_name} does not support "
                            f"{mobo_ff} motherboards."
                        ),
                        part_ids=[case.id, mobo.id],
                    )
                )
                collision_ids.update([case.id, mobo.id])

        max_gpu_len = float(case.specs.get("max_gpu_length_mm", 9999.0))
        # Deduct front fan/radiator thickness from GPU clearance if front-mounted
        if cooler and cooler.specs.get("cooler_type") == "AIO" and cooler.specs.get("mount_zone") == "front":
            max_gpu_len -= float(cooler.dimensions_mm.get("height", 52.0))
        for gpu in gpus:
            gpu_len = float(gpu.dimensions_mm.get("length", 0.0))
            if gpu_len > max_gpu_len:
                errors.append(
                    CompatibilityIssue(
                        code="GPU_CASE_LENGTH_COLLISION",
                        severity="ERROR",
                        message=(
                            f"GPU {gpu.model_name} ({gpu_len:.1f} mm) exceeds "
                            f"{case.model_name} max GPU clearance ({max_gpu_len:.1f} mm)."
                        ),
                        part_ids=[gpu.id, case.id],
                    )
                )
                collision_ids.update([gpu.id, case.id])

        if cooler:
            cooler_type = cooler.specs.get("cooler_type", "Air")
            if cooler_type == "Air":
                cooler_h = float(
                    cooler.dimensions_mm.get(
                        "height", cooler.specs.get("height_mm", 0.0)
                    )
                )
                max_cooler_h = float(case.specs.get("max_cooler_height_mm", 9999.0))
                if cooler_h > max_cooler_h:
                    errors.append(
                        CompatibilityIssue(
                            code="COOLER_CASE_HEIGHT_COLLISION",
                            severity="ERROR",
                            message=(
                                f"Cooler {cooler.model_name} ({cooler_h:.1f} mm) exceeds "
                                f"{case.model_name} max cooler height ({max_cooler_h:.1f} mm)."
                            ),
                            part_ids=[cooler.id, case.id],
                        )
                    )
                    collision_ids.update([cooler.id, case.id])
            elif cooler_type == "AIO":
                rad_mm = int(cooler.specs.get("radiator_size_mm", 0))
                supported_rads = case.specs.get("radiator_support_mm", [])
                max_rad = int(case.specs.get("max_radiator_mm", 9999))
                if rad_mm and (
                    (supported_rads and rad_mm not in supported_rads)
                    or rad_mm > max_rad
                ):
                    errors.append(
                        CompatibilityIssue(
                            code="RADIATOR_CASE_CLEARANCE_COLLISION",
                            severity="ERROR",
                            message=(
                                f"AIO Radiator {cooler.model_name} ({rad_mm} mm) does not "
                                f"fit in {case.model_name} (supported: {supported_rads})."
                            ),
                            part_ids=[cooler.id, case.id],
                        )
                    )
                    collision_ids.update([cooler.id, case.id])

    @staticmethod
    def _check_psu(
        psu: Optional[PartInput],
        gpus: List[PartInput],
        peak_tdp: int,
        recommended_psu: int,
        strict_mode: bool,
        errors: List[CompatibilityIssue],
        warnings: List[CompatibilityIssue],
    ) -> None:
        if not psu:
            return

        psu_watts = int(psu.specs.get("wattage", 0))
        if psu_watts < peak_tdp:
            errors.append(
                CompatibilityIssue(
                    code="PSU_WATTAGE_INSUFFICIENT",
                    severity="ERROR",
                    message=(
                        f"PSU {psu.model_name} ({psu_watts}W) is below estimated "
                        f"peak system draw ({peak_tdp}W)."
                    ),
                    part_ids=[psu.id],
                )
            )
        elif psu_watts < recommended_psu:
            issue = CompatibilityIssue(
                code="PSU_HEADROOM_LOW",
                severity="ERROR" if strict_mode else "WARNING",
                message=(
                    f"PSU {psu.model_name} ({psu_watts}W) is below recommended "
                    f"wattage with headroom ({recommended_psu}W)."
                ),
                part_ids=[psu.id],
            )
            if strict_mode:
                errors.append(issue)
            else:
                warnings.append(issue)

        req_8pin = sum(int(g.specs.get("pcie_8pin_required", 0)) for g in gpus)
        req_12vhpwr = sum(int(g.specs.get("12vhpwr_required", 0)) for g in gpus)
        avail_8pin = int(psu.specs.get("pcie_8pin_count", 0))
        avail_12vhpwr = int(psu.specs.get("12vhpwr_count", 0))

        if req_8pin > avail_8pin:
            errors.append(
                CompatibilityIssue(
                    code="PSU_PCIE_8PIN_INSUFFICIENT",
                    severity="ERROR",
                    message=(
                        f"GPU(s) require {req_8pin}x 8-pin PCIe connectors, "
                        f"but {psu.model_name} provides {avail_8pin}."
                    ),
                    part_ids=[psu.id] + [g.id for g in gpus],
                )
            )

        if req_12vhpwr > avail_12vhpwr:
            remaining_8pin = avail_8pin - req_8pin
            if remaining_8pin >= 2 * (req_12vhpwr - avail_12vhpwr):
                warnings.append(
                    CompatibilityIssue(
                        code="PSU_12VHPWR_ADAPTER_REQUIRED",
                        severity="WARNING",
                        message=(
                            f"{psu.model_name} lacks native 12VHPWR connector(s); "
                            "an included 2x 8-pin to 12VHPWR adapter will be required."
                        ),
                        part_ids=[psu.id] + [g.id for g in gpus],
                    )
                )
            else:
                errors.append(
                    CompatibilityIssue(
                        code="PSU_12VHPWR_CONNECTORS_INSUFFICIENT",
                        severity="ERROR",
                        message=(
                            f"GPU(s) require {req_12vhpwr}x 12VHPWR connector(s), and "
                            f"{psu.model_name} lacks native or adapter capacity."
                        ),
                        part_ids=[psu.id] + [g.id for g in gpus],
                    )
                )

    @staticmethod
    def _check_accessories(
        gpus: List[PartInput],
        monitors: List[PartInput],
        headphones: List[PartInput],
        mobo: Optional[PartInput],
        ups: Optional[PartInput],
        total_with_monitors: int,
        errors: List[CompatibilityIssue],
        warnings: List[CompatibilityIssue],
    ) -> None:
        if gpus and monitors:
            outputs: Dict[str, int] = {}
            for gpu in gpus:
                for port_name, count in gpu.specs.get("display_outputs", {}).items():
                    outputs[port_name] = outputs.get(port_name, 0) + int(count)

            total_gpu_ports = sum(outputs.values())
            if len(monitors) > total_gpu_ports:
                errors.append(
                    CompatibilityIssue(
                        code="GPU_MONITOR_PORT_COUNT_EXCEEDED",
                        severity="ERROR",
                        message=(
                            f"{len(monitors)} monitors selected, but GPU(s) only "
                            f"provide {total_gpu_ports} display outputs."
                        ),
                        part_ids=[g.id for g in gpus] + [m.id for m in monitors],
                    )
                )
            else:
                for mon in monitors:
                    mon_inputs = set(mon.specs.get("inputs", []))
                    if mon_inputs and not any(
                        outputs.get(inp, 0) > 0 for inp in mon_inputs
                    ):
                        errors.append(
                            CompatibilityIssue(
                                code="GPU_MONITOR_PORT_TYPE_MISMATCH",
                                severity="ERROR",
                                message=(
                                    f"Monitor {mon.model_name} inputs ({sorted(mon_inputs)}) "
                                    "do not match available GPU display outputs."
                                ),
                                part_ids=[mon.id] + [g.id for g in gpus],
                            )
                        )

        if mobo and headphones:
            max_ohm = int(mobo.specs.get("max_headphone_impedance_ohm", 80))
            for hp in headphones:
                hp_ohm = int(hp.specs.get("impedance_ohm", 32))
                if hp_ohm > max_ohm:
                    warnings.append(
                        CompatibilityIssue(
                            code="HEADPHONE_IMPEDANCE_HIGH",
                            severity="WARNING",
                            message=(
                                f"{hp.model_name} ({hp_ohm} Ω) exceeds motherboard "
                                f"audio codec rating ({max_ohm} Ω); an external DAC/amp is recommended."
                            ),
                            part_ids=[hp.id, mobo.id],
                        )
                    )

        if ups:
            ups_max_watts = int(ups.specs.get("max_watts", 0))
            if ups_max_watts and total_with_monitors > ups_max_watts:
                errors.append(
                    CompatibilityIssue(
                        code="UPS_CAPACITY_EXCEEDED",
                        severity="ERROR",
                        message=(
                            f"UPS {ups.model_name} ({ups_max_watts}W max) is undersized "
                            f"for system + monitor load ({total_with_monitors}W)."
                        ),
                        part_ids=[ups.id],
                    )
                )
