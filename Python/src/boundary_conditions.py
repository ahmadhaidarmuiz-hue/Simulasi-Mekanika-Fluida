
import numpy as np


# =====================================================
# VALIDASI PARAMETER
# =====================================================

def validate_positive_parameter(value, name):

    if not np.isfinite(value) or value <= 0:
        raise ValueError(
            f"{name} harus berupa bilangan positif dan valid."
        )


# =====================================================
# BATAS RESERVOIR HULU
# =====================================================

def reservoir_boundary(
    c_minus,
    wave_speed,
    upstream_head,
    gravity
):

    validate_positive_parameter(wave_speed, "Wave speed")
    validate_positive_parameter(gravity, "Gravity")

    if not np.isfinite(c_minus):
        raise ValueError("C- tidak valid.")

    if not np.isfinite(upstream_head):
        raise ValueError("Upstream head tidak valid.")

    # Tinggi tekan reservoir tetap.
    head = upstream_head

    # Persamaan karakteristik C-.
    velocity = (
        c_minus
        + gravity * head / wave_speed
    )

    return head, velocity


# =====================================================
# BATAS SAMBUNGAN DUA PIPA
# =====================================================

def junction_boundary(
    c_plus,
    c_minus,
    pipe1,
    pipe2,
    gravity
):

    validate_positive_parameter(gravity, "Gravity")

    if not np.isfinite(c_plus) or not np.isfinite(c_minus):
        raise ValueError("Nilai karakteristik tidak valid.")

    a1 = float(pipe1["wave_speed"])
    a2 = float(pipe2["wave_speed"])

    area1 = float(pipe1["area"])
    area2 = float(pipe2["area"])

    validate_positive_parameter(a1, "Wave speed pipe 1")
    validate_positive_parameter(a2, "Wave speed pipe 2")
    validate_positive_parameter(area1, "Area pipe 1")
    validate_positive_parameter(area2, "Area pipe 2")

    # Kontinuitas debit dan kesamaan head:
    # Q1 = Q2 = Q
    # H1 = H2 = H

    numerator = (
        a1 * c_plus
        + a2 * c_minus
    )

    denominator = (
        a1 / area1
        + a2 / area2
    )

    flow_rate = numerator / denominator

    # Tinggi tekan pada sambungan.
    head = (
        a1 / gravity
        * (c_plus - flow_rate / area1)
    )

    # Kecepatan aliran pada masing-masing pipa.
    velocity1 = flow_rate / area1
    velocity2 = flow_rate / area2

    if not np.all(np.isfinite([
        head, velocity1, velocity2, flow_rate
    ])):
        raise FloatingPointError(
            "Hasil perhitungan sambungan pipa tidak valid."
        )

    return head, velocity1, velocity2, flow_rate


# =====================================================
# BATAS KATUP
# =====================================================

def valve_boundary(
    c_plus,
    velocity_valve,
    wave_speed,
    gravity
):

    validate_positive_parameter(wave_speed, "Wave speed")
    validate_positive_parameter(gravity, "Gravity")

    if not np.isfinite(c_plus):
        raise ValueError("C+ tidak valid.")

    if not np.isfinite(velocity_valve):
        raise ValueError("Kecepatan katup tidak valid.")

    # Persamaan karakteristik C+ pada batas katup.
    head = (
        wave_speed / gravity
        * (c_plus - velocity_valve)
    )

    if not np.isfinite(head):
        raise FloatingPointError(
            "Head pada batas katup tidak valid."
        )

    return head
