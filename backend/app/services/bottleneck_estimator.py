"""Deterministic CPU/GPU bottleneck estimator at 1080p, 1440p, and 4K."""

from typing import Optional

from app.schemas.catalog import BottleneckReport, ResolutionBottleneck
from app.services.compatibility_engine import PartInput


class BottleneckEstimator:
    """Estimates CPU vs. GPU balance across standard gaming resolutions."""

    # Higher GPU weight at higher resolutions; higher CPU weight at 1080p
    _RESOLUTION_WEIGHTS = {
        "1080p": (1.10, 0.90),
        "1440p": (0.95, 1.05),
        "4K": (0.80, 1.25),
    }

    def estimate(
        self, cpu: Optional[PartInput], gpu: Optional[PartInput]
    ) -> BottleneckReport:
        if not cpu or not gpu:
            return BottleneckReport(resolutions=[])

        cpu_tier = float(cpu.specs.get("gaming_tier", 75))
        gpu_tier = float(gpu.specs.get("gaming_tier", 75))

        results = []
        for res, (cpu_w, gpu_w) in self._RESOLUTION_WEIGHTS.items():
            eff_cpu = cpu_tier * cpu_w
            eff_gpu = gpu_tier * gpu_w
            denom = max(eff_cpu, eff_gpu, 1.0)
            diff_pct = round(abs(eff_cpu - eff_gpu) / denom * 100.0, 1)

            if diff_pct <= 8.0:
                limiting = "Balanced"
                summary = f"Well-matched CPU & GPU pairing at {res} ({diff_pct}% variance)."
            elif eff_cpu < eff_gpu:
                limiting = "CPU"
                summary = (
                    f"CPU-bound by ~{diff_pct}% at {res}; "
                    f"{cpu.model_name} may limit peak frame rates."
                )
            else:
                limiting = "GPU"
                summary = (
                    f"GPU-bound by ~{diff_pct}% at {res}; "
                    f"{gpu.model_name} is the primary frame-rate limiter."
                )

            results.append(
                ResolutionBottleneck(
                    resolution=res,
                    bottleneck_percent=diff_pct,
                    limiting_component=limiting,
                    summary=summary,
                )
            )

        return BottleneckReport(resolutions=results)
