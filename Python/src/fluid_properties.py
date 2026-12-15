
import numpy as np


# =====================================================
# BILANGAN REYNOLDS
# =====================================================

def reynolds_number(rho, velocity, diameter, mu):

    parameters = [rho, velocity, diameter, mu]

    if not np.all(np.isfinite(parameters)):
        raise ValueError("Parameter Reynolds tidak valid.")

    if rho <= 0 or diameter <= 0 or mu <= 0:
        raise ValueError(
            "Densitas, diameter, dan viskositas harus positif."
        )

    return rho * abs(velocity) * diameter / mu


# =====================================================
# FAKTOR GESEKAN DARCY
# =====================================================

def darcy_friction_factor(
    reynolds,
    roughness,
    diameter
):

    if not np.all(np.isfinite([
        reynolds, roughness, diameter
    ])):
        raise ValueError(
            "Parameter faktor gesekan tidak valid."
        )

    if roughness < 0 or diameter <= 0:
        raise ValueError(
            "Kekasaran tidak boleh negatif dan diameter harus positif."
        )

    if reynolds <= 0:
        return 0.0

    # Aliran laminar: Hagen-Poiseuille
    if reynolds <= 2320:
        return 64.0 / reynolds

    # Aliran turbulen: Colebrook-White
    relative_roughness = roughness / diameter

    friction = 0.02

    for _ in range(100):

        rhs = -2.0 * np.log10(
            relative_roughness / 3.7
            + 2.51 / (reynolds * np.sqrt(friction))
        )

        friction_new = 1.0 / rhs**2

        if abs(friction_new - friction) < 1e-12:
            friction = friction_new
            break

        friction = friction_new

    return friction


# =====================================================
# FAKTOR GESEKAN DARCY - VERSI VEKTOR
# =====================================================

def darcy_friction_factor_array(
    reynolds,
    roughness,
    diameter
):
    """Vectorized Darcy factor using laminar law and Colebrook-White."""

    Re = np.asarray(reynolds, dtype=float)

    if (
        diameter <= 0
        or roughness < 0
        or np.any(~np.isfinite(Re))
        or np.any(Re < 0)
    ):
        raise ValueError(
            "Parameter faktor gesekan tidak valid."
        )

    f = np.zeros_like(Re)

    laminar = (Re > 0) & (Re <= 2320)
    turbulent = Re > 2320

    f[laminar] = 64.0 / Re[laminar]

    if np.any(turbulent):

        Rt = Re[turbulent]
        rr = roughness / diameter

        # Iterasi Colebrook-White.
        ft = np.full_like(Rt, 0.02)

        for _ in range(8):

            inv_sqrt_f = -2.0 * np.log10(
                rr / 3.7
                + 2.51 / (Rt * np.sqrt(ft))
            )

            ft = 1.0 / (inv_sqrt_f * inv_sqrt_f)

        f[turbulent] = ft

    return f
