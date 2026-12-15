
import numpy as np

from src.friction_models import (
    calculate_friction_head_gradient,
    initialize_vardy_brown_state,
    update_vardy_brown_state,
    calculate_vardy_brown_gradient
)

from src.boundary_conditions import (
    reservoir_boundary,
    junction_boundary,
    valve_boundary
)


def solve_moc(pipe1, pipe2, initial, config):

    # =================================================
    # 1. PARAMETER SIMULASI
    # =================================================

    dt = float(config["dt"])
    total_time = float(config["simulation_time"])

    rho = float(config["rho"])
    mu = float(config["mu"])
    roughness = float(config["roughness"])
    gravity = float(config["gravity"])

    upstream_head = float(config["upstream_head"])
    closing_time = float(config["closing_time"])

    friction_model = str(
        config.get("friction_model", "quasi_steady")
    ).lower()

    if friction_model not in (
        "quasi_steady",
        "vardy_brown"
    ):
        raise ValueError("Model gesekan tidak dikenal.")

    parameters = [
        dt, total_time, rho, mu, roughness,
        gravity, upstream_head, closing_time
    ]

    if not np.all(np.isfinite(parameters)):
        raise ValueError(
            "Parameter simulasi mengandung nilai tidak valid."
        )

    if dt <= 0 or total_time <= 0:
        raise ValueError(
            "dt dan waktu simulasi harus positif."
        )

    if rho <= 0 or mu <= 0 or gravity <= 0:
        raise ValueError(
            "Sifat fluida dan gravitasi harus positif."
        )

    if roughness < 0:
        raise ValueError(
            "Kekasaran pipa tidak boleh negatif."
        )

    if upstream_head <= 0:
        raise ValueError(
            "Head reservoir harus positif."
        )

    if closing_time < 0:
        raise ValueError(
            "Waktu penutupan katup tidak boleh negatif."
        )

    a1 = float(pipe1["wave_speed"])
    a2 = float(pipe2["wave_speed"])

    dx1 = float(pipe1["dx"])
    dx2 = float(pipe2["dx"])

    if min(a1, a2, dx1, dx2) <= 0:
        raise ValueError(
            "Parameter grid dan kecepatan gelombang harus positif."
        )

    # Courant number harus sama dengan satu.
    courant1 = a1 * dt / dx1
    courant2 = a2 * dt / dx2

    if not np.isclose(
        courant1, 1.0, rtol=1e-6, atol=1e-9
    ):
        raise ValueError(
            "Courant number pipa 1 tidak sama dengan 1."
        )

    if not np.isclose(
        courant2, 1.0, rtol=1e-6, atol=1e-9
    ):
        raise ValueError(
            "Courant number pipa 2 tidak sama dengan 1."
        )

    # =================================================
    # 2. KONDISI AWAL
    # =================================================

    h1 = np.asarray(
        initial["head1"], dtype=float
    ).copy()

    h2 = np.asarray(
        initial["head2"], dtype=float
    ).copy()

    v1 = np.asarray(
        initial["velocity1"], dtype=float
    ).copy()

    v2 = np.asarray(
        initial["velocity2"], dtype=float
    ).copy()

    if h1.ndim != 1 or h2.ndim != 1:
        raise ValueError(
            "Array head harus berdimensi satu."
        )

    if v1.ndim != 1 or v2.ndim != 1:
        raise ValueError(
            "Array velocity harus berdimensi satu."
        )

    if len(h1) != int(pipe1["intervals"]) + 1:
        raise ValueError(
            "Ukuran head1 tidak sesuai grid."
        )

    if len(h2) != int(pipe2["intervals"]) + 1:
        raise ValueError(
            "Ukuran head2 tidak sesuai grid."
        )

    if len(v1) != len(h1) or len(v2) != len(h2):
        raise ValueError(
            "Ukuran velocity tidak sesuai dengan head."
        )

    if not all(
        np.all(np.isfinite(x))
        for x in (h1, h2, v1, v2)
    ):
        raise ValueError(
            "Kondisi awal mengandung NaN atau tak hingga."
        )

    initial_valve_head = float(
        initial["initial_head_valve"]
    )

    initial_velocity2 = float(
        initial["velocity_initial2"]
    )

    if not np.isfinite(initial_valve_head):
        raise ValueError(
            "Head awal katup tidak valid."
        )

    if not np.isfinite(initial_velocity2):
        raise ValueError(
            "Kecepatan awal katup tidak valid."
        )

    # =================================================
    # 3. INISIALISASI VARDY-BROWN
    # =================================================

    state1 = None
    state2 = None

    if friction_model == "vardy_brown":

        state1 = initialize_vardy_brown_state(
            v1,
            pipe1["diameter"],
            rho,
            mu
        )

        state2 = initialize_vardy_brown_state(
            v2,
            pipe2["diameter"],
            rho,
            mu
        )

    # =================================================
    # 4. FUNGSI PERHITUNGAN GESEKAN
    # =================================================

    def calculate_friction_array(
        velocity,
        diameter,
        state
    ):

        if friction_model == "quasi_steady":

            gradient = np.empty_like(
                velocity,
                dtype=float
            )

            for i, vel in enumerate(velocity):

                gradient[i], _, _ = (
                    calculate_friction_head_gradient(
                        float(vel),
                        diameter,
                        rho,
                        mu,
                        roughness,
                        gravity
                    )
                )

            return gradient

        total, _, _ = calculate_vardy_brown_gradient(
            velocity,
            diameter,
            rho,
            mu,
            roughness,
            gravity,
            state
        )

        return total

    # =================================================
    # 5. PENYIMPANAN HASIL
    # =================================================

    n_steps = (
        int(np.floor(total_time / dt + 1e-12)) + 1
    )

    times = np.arange(
        n_steps,
        dtype=float
    ) * dt

    valve_heads = np.empty(n_steps)
    pressure_changes = np.empty(n_steps)
    valve_velocities = np.empty(n_steps)

    pressure_scale = rho * gravity / 1e5

    # =================================================
    # 6. PERHITUNGAN METHOD OF CHARACTERISTICS
    # =================================================

    for step, current_time in enumerate(times):

        if step > 0:

            # -----------------------------------------
            # GESEKAN PADA KONDISI WAKTU SEBELUMNYA
            # -----------------------------------------

            j1 = calculate_friction_array(
                v1,
                pipe1["diameter"],
                state1
            )

            j2 = calculate_friction_array(
                v2,
                pipe2["diameter"],
                state2
            )

            # Kondisi baru.
            nh1 = h1.copy()
            nh2 = h2.copy()

            nv1 = v1.copy()
            nv2 = v2.copy()

            # -----------------------------------------
            # INTERIOR PIPA 1
            # -----------------------------------------

            for i in range(
                1,
                int(pipe1["intervals"])
            ):

                cp = (
                    v1[i - 1]
                    + gravity / a1 * h1[i - 1]
                    - gravity * j1[i - 1] * dt
                )

                cm = (
                    v1[i + 1]
                    - gravity / a1 * h1[i + 1]
                    - gravity * j1[i + 1] * dt
                )

                nh1[i] = (
                    a1 / (2.0 * gravity)
                    * (cp - cm)
                )

                nv1[i] = 0.5 * (cp + cm)

            # -----------------------------------------
            # INTERIOR PIPA 2
            # -----------------------------------------

            for i in range(
                1,
                int(pipe2["intervals"])
            ):

                cp = (
                    v2[i - 1]
                    + gravity / a2 * h2[i - 1]
                    - gravity * j2[i - 1] * dt
                )

                cm = (
                    v2[i + 1]
                    - gravity / a2 * h2[i + 1]
                    - gravity * j2[i + 1] * dt
                )

                nh2[i] = (
                    a2 / (2.0 * gravity)
                    * (cp - cm)
                )

                nv2[i] = 0.5 * (cp + cm)

            # -----------------------------------------
            # BATAS RESERVOIR HULU
            # -----------------------------------------

            cm = (
                v1[1]
                - gravity / a1 * h1[1]
                - gravity * j1[1] * dt
            )

            nh1[0], nv1[0] = reservoir_boundary(
                cm,
                a1,
                upstream_head,
                gravity
            )

            # -----------------------------------------
            # SAMBUNGAN DUA PIPA
            # -----------------------------------------

            cp = (
                v1[-2]
                + gravity / a1 * h1[-2]
                - gravity * j1[-2] * dt
            )

            cm = (
                v2[1]
                - gravity / a2 * h2[1]
                - gravity * j2[1] * dt
            )

            hj, vj1, vj2, _ = junction_boundary(
                cp,
                cm,
                pipe1,
                pipe2,
                gravity
            )

            nh1[-1] = hj
            nh2[0] = hj

            nv1[-1] = vj1
            nv2[0] = vj2

            # -----------------------------------------
            # BATAS KATUP
            # -----------------------------------------

            cp = (
                v2[-2]
                + gravity / a2 * h2[-2]
                - gravity * j2[-2] * dt
            )

            # Penutupan linear dari kecepatan awal ke nol.
            if closing_time == 0.0:

                valve_velocity = 0.0

            elif current_time < closing_time:

                valve_velocity = (
                    initial_velocity2
                    * (1.0 - current_time / closing_time)
                )

            else:

                valve_velocity = 0.0

            nh2[-1] = valve_boundary(
                cp,
                valve_velocity,
                a2,
                gravity
            )

            nv2[-1] = valve_velocity

            # -----------------------------------------
            # PEMBARUAN MEMORI VARDY-BROWN
            # -----------------------------------------

            if friction_model == "vardy_brown":

                update_vardy_brown_state(
                    state1,
                    nv1,
                    dt
                )

                update_vardy_brown_state(
                    state2,
                    nv2,
                    dt
                )

            # -----------------------------------------
            # PEMBARUAN KONDISI UTAMA
            # -----------------------------------------

            h1, h2 = nh1, nh2
            v1, v2 = nv1, nv2

        # ---------------------------------------------
        # TEKANAN PADA KATUP
        # ---------------------------------------------

        valve_head = h2[-1]

        pressure_change = (
            valve_head - initial_valve_head
        ) * pressure_scale

        valve_heads[step] = valve_head
        pressure_changes[step] = pressure_change
        valve_velocities[step] = v2[-1]

    # =================================================
    # 7. PEMERIKSAAN HASIL
    # =================================================

    if not all(
        np.all(np.isfinite(x))
        for x in (
            times,
            valve_heads,
            pressure_changes,
            valve_velocities
        )
    ):
        raise FloatingPointError(
            "Hasil simulasi mengandung NaN atau tak hingga."
        )

    return {

        "time": times,

        "valve_head": valve_heads,

        "pressure_change_bar": pressure_changes,

        "valve_velocity": valve_velocities,

        "friction_model": friction_model
    }
