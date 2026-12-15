
import numpy as np

from src.geometry import calculate_velocity
from src.friction_models import (
    calculate_friction_head_gradient
)


def create_initial_conditions(
    pipe1,
    pipe2,
    flow_rate,
    upstream_head,
    rho,
    mu,
    roughness,
    gravity
):

    # =================================================
    # 1. KECEPATAN AWAL ALIRAN
    # =================================================

    v1 = calculate_velocity(
        flow_rate,
        pipe1["diameter"]
    )

    v2 = calculate_velocity(
        flow_rate,
        pipe2["diameter"]
    )

    # =================================================
    # 2. GESEKAN AWAL PIPA 1
    # =================================================

    j1, f1, re1 = calculate_friction_head_gradient(
        v1,
        pipe1["diameter"],
        rho,
        mu,
        roughness,
        gravity
    )

    # =================================================
    # 3. GESEKAN AWAL PIPA 2
    # =================================================

    j2, f2, re2 = calculate_friction_head_gradient(
        v2,
        pipe2["diameter"],
        rho,
        mu,
        roughness,
        gravity
    )

    # =================================================
    # 4. KOORDINAT GRID
    # =================================================

    x1 = np.linspace(
        0,
        pipe1["length"],
        pipe1["intervals"] + 1
    )

    x2 = np.linspace(
        0,
        pipe2["length"],
        pipe2["intervals"] + 1
    )

    # =================================================
    # 5. DISTRIBUSI HEAD AWAL
    # =================================================

    head_loss_1 = j1 * pipe1["length"]

    head1 = upstream_head - j1 * x1

    head2_start = upstream_head - head_loss_1

    head2 = head2_start - j2 * x2

    # =================================================
    # 6. PEMERIKSAAN KONDISI AWAL
    # =================================================

    if not all(
        np.all(np.isfinite(value))
        for value in (head1, head2, x1, x2)
    ):
        raise FloatingPointError(
            "Kondisi awal mengandung NaN atau tak hingga."
        )

    if not np.isfinite(v1) or not np.isfinite(v2):
        raise FloatingPointError(
            "Kecepatan awal tidak valid."
        )

    # =================================================
    # 7. HASIL KONDISI AWAL
    # =================================================

    return {

        "velocity1": np.full_like(x1, v1),

        "velocity2": np.full_like(x2, v2),

        "head1": head1,

        "head2": head2,

        "velocity_initial1": v1,

        "velocity_initial2": v2,

        "friction_factor1": f1,

        "friction_factor2": f2,

        "reynolds1": re1,

        "reynolds2": re2,

        "initial_head_valve": head2[-1]
    }
