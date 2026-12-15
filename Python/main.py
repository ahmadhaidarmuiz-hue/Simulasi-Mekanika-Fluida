
import os
import csv

import config

from src.geometry import build_pipe
from src.initial_conditions import create_initial_conditions
from src.moc_solver import solve_moc


def main():

    # 1. Direktori output
    os.makedirs(config.OUTPUT_DIRECTORY, exist_ok=True)

    # 2. Membangun geometri pipa
    pipe1 = build_pipe(
        config.PIPE_1,
        config.N1,
        config.DT
    )

    pipe2 = build_pipe(
        config.PIPE_2,
        config.N2,
        config.DT
    )

    # 3. Konfigurasi simulasi
    simulation_config = {
        "dt": config.DT,
        "simulation_time": config.SIMULATION_TIME,
        "rho": config.RHO,
        "mu": config.MU,
        "roughness": config.ROUGHNESS,
        "gravity": config.G,
        "upstream_head": config.INITIAL_HEAD,
        "closing_time": config.VALVE_CLOSING_TIME,
        "friction_model": config.FRICTION_MODEL
    }

    # 4. Kondisi awal
    initial = create_initial_conditions(
        pipe1,
        pipe2,
        config.INITIAL_FLOW,
        config.INITIAL_HEAD,
        config.RHO,
        config.MU,
        config.ROUGHNESS,
        config.G
    )

    # 5. Informasi simulasi
    print("\nWATER HAMMER - MOC SIMULATION")
    print("=" * 50)

    print(f"Friction model : {config.FRICTION_MODEL}")
    print(f"Initial flow   : {config.INITIAL_FLOW:.8e} m3/s")

    print(
        f"Velocity pipe 1 : "
        f"{initial['velocity_initial1']:.6f} m/s"
    )

    print(
        f"Velocity pipe 2 : "
        f"{initial['velocity_initial2']:.6f} m/s"
    )

    print(
        f"Grid wave speed 1 : "
        f"{pipe1['wave_speed']:.3f} m/s"
    )

    print(
        f"Grid wave speed 2 : "
        f"{pipe2['wave_speed']:.3f} m/s"
    )

    print(f"Time step      : {config.DT:.8e} s")
    print(f"Simulation time: {config.SIMULATION_TIME:.2f} s")

    # 6. Menjalankan simulasi
    print("\nRunning simulation...")

    result = solve_moc(
        pipe1,
        pipe2,
        initial,
        simulation_config
    )

    # 7. Menyimpan hasil simulasi
    output_path = os.path.join(
        config.OUTPUT_DIRECTORY,
        f"pressure_history_{config.FRICTION_MODEL}.csv"
    )

    with open(output_path, "w", newline="") as file:

        writer = csv.writer(file)

        writer.writerow([
            "friction_model",
            "time_s",
            "valve_head_m",
            "pressure_change_bar",
            "valve_velocity_m_s"
        ])

        for i in range(len(result["time"])):

            writer.writerow([
                result["friction_model"],
                result["time"][i],
                result["valve_head"][i],
                result["pressure_change_bar"][i],
                result["valve_velocity"][i]
            ])

    # 8. Ringkasan hasil
    print("\nSIMULATION COMPLETED")
    print("=" * 50)

    print(
        "Maximum pressure change : "
        f"{result['pressure_change_bar'].max():.6f} bar"
    )

    print(
        "Minimum pressure change : "
        f"{result['pressure_change_bar'].min():.6f} bar"
    )

    print(f"Number of time steps    : {len(result['time'])}")
    print(f"CSV saved                : {output_path}")


if __name__ == "__main__":
    main()
