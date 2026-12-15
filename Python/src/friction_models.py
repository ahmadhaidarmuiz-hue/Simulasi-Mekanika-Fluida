
import numpy as np

from src.fluid_properties import (
    reynolds_number,
    darcy_friction_factor
)

# =====================================================
# NUMBA (OPSIONAL)
# =====================================================

try:
    from numba import njit
    NUMBA_AVAILABLE = True
except ImportError:
    NUMBA_AVAILABLE = False


if NUMBA_AVAILABLE:

    @njit(cache=True)
    def _update_memory_numba(
        memory,
        previous,
        current,
        decay,
        factor,
        dt
    ):
        n, m = memory.shape

        for i in range(n):
            acceleration = (
                current[i] - previous[i]
            ) / dt

            for k in range(m):
                memory[i, k] = (
                    memory[i, k] * decay[k]
                    + acceleration * factor[k] * dt
                )


# =====================================================
# KOEFISIEN VITKOVSKY ET AL. (2004), TABEL A1
# =====================================================

M_COEFF = np.array([
    5.03362, 6.4876, 10.7735, 19.904, 37.4754,
    70.7117, 133.46, 251.933, 476.597, 932.86
], dtype=float)

N_COEFF = np.array([
    4.78793, 51.0897, 210.868, 765.03, 2731.01,
    9731.44, 34668.5, 123511.0, 440374.0, 1590300.0
], dtype=float)


# =====================================================
# VALIDASI PARAMETER
# =====================================================

def validate_physical_parameters(
    diameter,
    rho,
    mu,
    gravity
):
    values = [diameter, rho, mu, gravity]

    if not np.all(np.isfinite(values)):
        raise ValueError(
            "Parameter fisika harus bernilai hingga."
        )

    if min(values) <= 0:
        raise ValueError(
            "Diameter, densitas, viskositas, dan gravitasi "
            "harus positif."
        )


# =====================================================
# GESEKAN KUASI-TUNAK DARCY-WEISBACH
# =====================================================

def calculate_friction_head_gradient(
    velocity,
    diameter,
    rho,
    mu,
    roughness,
    gravity
):
    validate_physical_parameters(
        diameter, rho, mu, gravity
    )

    if not np.isfinite(velocity):
        raise ValueError("Kecepatan tidak valid.")

    if not np.isfinite(roughness) or roughness < 0:
        raise ValueError(
            "Kekasaran harus bernilai positif atau nol."
        )

    Re = reynolds_number(
        rho, velocity, diameter, mu
    )

    friction_factor = darcy_friction_factor(
        Re, roughness, diameter
    )

    gradient = (
        friction_factor
        * velocity
        * abs(velocity)
        / (2.0 * gravity * diameter)
    )

    return gradient, friction_factor, Re


# =====================================================
# GESEKAN DARCY-WEISBACH UNTUK ARRAY
# =====================================================

def calculate_friction_head_gradient_array(
    velocity,
    diameter,
    rho,
    mu,
    roughness,
    gravity
):
    validate_physical_parameters(
        diameter, rho, mu, gravity
    )

    if not np.isfinite(roughness) or roughness < 0:
        raise ValueError(
            "Kekasaran harus bernilai positif atau nol."
        )

    velocity = np.asarray(velocity, dtype=float)

    if not np.all(np.isfinite(velocity)):
        raise ValueError(
            "Array kecepatan mengandung nilai tidak valid."
        )

    Re = (
        rho * np.abs(velocity) * diameter / mu
    )

    friction = np.zeros_like(Re, dtype=float)

    # Aliran laminar
    laminar = (Re > 0) & (Re <= 2320)
    friction[laminar] = 64.0 / Re[laminar]

    # Aliran turbulen: Colebrook-White
    turbulent = Re > 2320

    if np.any(turbulent):
        Re_t = Re[turbulent]

        relative_roughness = roughness / diameter

        f = np.full_like(Re_t, 0.02)

        for _ in range(100):
            rhs = -2.0 * np.log10(
                relative_roughness / 3.7
                + 2.51 / (Re_t * np.sqrt(f))
            )

            f_new = 1.0 / rhs**2

            if np.max(np.abs(f_new - f)) < 1e-12:
                f = f_new
                break

            f = f_new

        friction[turbulent] = f

    return (
        friction
        * velocity
        * np.abs(velocity)
        / (2.0 * gravity * diameter)
    )


# =====================================================
# INISIALISASI MODEL VARDY-BROWN
# =====================================================

def initialize_vardy_brown_state(
    velocity,
    diameter,
    rho,
    mu
):
    velocity = np.asarray(
        velocity, dtype=float
    )

    validate_physical_parameters(
        diameter, rho, mu, 1.0
    )

    if velocity.ndim != 1 or velocity.size == 0:
        raise ValueError(
            "Kecepatan harus berupa array 1D dan tidak kosong."
        )

    if not np.all(np.isfinite(velocity)):
        raise ValueError(
            "Kecepatan mengandung nilai tidak valid."
        )

    reynolds_values = np.array([
        reynolds_number(rho, v, diameter, mu)
        for v in velocity
    ])

    reynolds_reference = float(
        np.mean(reynolds_values)
    )

    if not 2000 < reynolds_reference < 1e8:
        raise ValueError(
            "Reynolds berada di luar rentang penggunaan "
            "formulasi Vardy-Brown yang diterapkan."
        )

    # Viskositas kinematik fluida
    nu = mu / rho

    # Asumsi rasio viskositas dinding terhadap
    # viskositas laminar = 1.
    viscosity_ratio = 1.0

    # Persamaan (A15)
    # A* = 1/2 sqrt(nu_w / (pi nu_lam))
    A_star = 0.5 * np.sqrt(
        viscosity_ratio / np.pi
    )

    # Parameter Vardy-Brown
    kappa = np.log10(
        15.29 * reynolds_reference**(-0.0567)
    )

    B_star = (
        reynolds_reference**kappa / 12.86
    )

    # Laju peluruhan eksponensial
    decay_rates = (
        N_COEFF + B_star
    ) * (4.0 * nu / diameter**2)

    return {
        "memory": np.zeros(
            (velocity.size, len(M_COEFF)),
            dtype=float
        ),
        "previous_velocity": velocity.copy(),
        "A_star": A_star,
        "B_star": B_star,
        "kappa": kappa,
        "reynolds_reference": reynolds_reference,
        "decay_rates": decay_rates,
        "diameter": diameter,
        "rho": rho,
        "mu": mu
    }


# =====================================================
# PEMBARUAN MEMORI VARDY-BROWN
# =====================================================

def update_vardy_brown_state(
    state,
    new_velocity,
    dt
):
    new_velocity = np.asarray(
        new_velocity, dtype=float
    )

    if not np.isfinite(dt) or dt <= 0:
        raise ValueError(
            "dt harus positif dan valid."
        )

    previous_velocity = state["previous_velocity"]

    if new_velocity.shape != previous_velocity.shape:
        raise ValueError(
            "Ukuran kecepatan tidak sesuai dengan state."
        )

    if not np.all(np.isfinite(new_velocity)):
        raise ValueError(
            "Kecepatan baru tidak valid."
        )

    lam = state["decay_rates"]

    # Peluruhan eksponensial
    x = lam * dt
    decay = np.exp(-x)

    # Integral eksponensial untuk percepatan
    # konstan selama satu interval waktu
    factor = np.ones_like(lam)

    nonzero = np.abs(x) > 1e-12

    factor[nonzero] = (
        -np.expm1(-x[nonzero]) / x[nonzero]
    )

    if NUMBA_AVAILABLE:
        _update_memory_numba(
            state["memory"],
            previous_velocity,
            new_velocity,
            decay,
            factor,
            dt
        )

    else:
        acceleration = (
            new_velocity - previous_velocity
        ) / dt

        state["memory"] = (
            state["memory"] * decay[np.newaxis, :]
            + acceleration[:, np.newaxis]
            * factor[np.newaxis, :]
            * dt
        )

    state["previous_velocity"] = new_velocity.copy()


# =====================================================
# GRADIEN GESEKAN VARDY-BROWN
# =====================================================

def calculate_vardy_brown_gradient(
    velocity,
    diameter,
    rho,
    mu,
    roughness,
    gravity,
    state
):
    velocity = np.asarray(
        velocity, dtype=float
    )

    validate_physical_parameters(
        diameter, rho, mu, gravity
    )

    if velocity.shape != state["previous_velocity"].shape:
        raise ValueError(
            "Ukuran kecepatan tidak sesuai dengan state."
        )

    if not np.all(np.isfinite(velocity)):
        raise ValueError(
            "Kecepatan tidak valid."
        )

    if not np.isclose(
        diameter, state["diameter"]
    ):
        raise ValueError(
            "Diameter tidak sesuai dengan state Vardy-Brown."
        )

    # 1. Gesekan kuasi-tunak
    steady_gradient = calculate_friction_head_gradient_array(
        velocity,
        diameter,
        rho,
        mu,
        roughness,
        gravity
    )

    # 2. Integral memori gesekan tak tunak
    unsteady_integral = (
        state["A_star"]
        * np.sum(
            state["memory"] * M_COEFF[np.newaxis, :],
            axis=1
        )
    )

    unsteady_gradient = (
        16.0 * mu
        / (rho * gravity * diameter**2)
        * unsteady_integral
    )

    # 3. Total gradien gesekan
    total_gradient = (
        steady_gradient + unsteady_gradient
    )

    return (
        total_gradient,
        steady_gradient,
        unsteady_gradient
    )
