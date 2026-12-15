
import numpy as np


def calculate_area(diameter):

    if not np.isfinite(diameter) or diameter <= 0:
        raise ValueError("Diameter harus positif dan valid.")

    return np.pi * diameter**2 / 4.0


def calculate_velocity(flow_rate, diameter):

    if not np.isfinite(flow_rate):
        raise ValueError("Debit tidak valid.")

    if flow_rate < 0:
        raise ValueError("Debit tidak boleh negatif.")

    area = calculate_area(diameter)

    return flow_rate / area


def build_pipe(pipe_config, intervals, dt):

    length = float(pipe_config["length"])
    diameter = float(pipe_config["diameter"])
    reference_speed = float(
        pipe_config["wave_speed_reference"]
    )

    if not np.all(np.isfinite([
        length, diameter, reference_speed, dt
    ])):
        raise ValueError("Parameter geometri tidak valid.")

    if length <= 0 or diameter <= 0:
        raise ValueError("Panjang dan diameter harus positif.")

    if reference_speed <= 0 or dt <= 0:
        raise ValueError("Wave speed dan dt harus positif.")

    if not isinstance(intervals, (int, np.integer)):
        raise TypeError(
            "Jumlah interval harus berupa bilangan bulat."
        )

    if intervals < 1:
        raise ValueError("Jumlah interval minimal satu.")

    dx = length / intervals

    # Penyesuaian kecepatan gelombang agar Courant = 1.
    wave_speed_grid = dx / dt

    return {
        "length": length,
        "diameter": diameter,
        "area": calculate_area(diameter),
        "intervals": intervals,
        "dx": dx,
        "wave_speed": wave_speed_grid,
        "wave_speed_reference": reference_speed
    }
