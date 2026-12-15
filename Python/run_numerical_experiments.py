
"""
EKSPERIMEN NUMERIK WATER HAMMER
Metode: Method of Characteristics (MOC)
Model gesekan: Vardy-Brown

Eksperimen:
A. Variasi debit awal
B. Variasi waktu penutupan katup

Keluaran:
- CSV setiap skenario
- CSV ringkasan eksperimen
- Grafik variasi debit
- Grafik variasi waktu penutupan
"""

from pathlib import Path

import numpy as np
import pandas as pd

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

import config

from src.geometry import build_pipe
from src.initial_conditions import create_initial_conditions
from src.moc_solver import solve_moc


# ============================================================
# 1. DIREKTORI PROYEK DAN HASIL
# ============================================================

ROOT = Path(__file__).resolve().parent

OUTPUT_DIR = (
    ROOT / "results" / "numerical_experiments"
)

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)


# ============================================================
# 2. MEMBANGUN GEOMETRI PIPA
# ============================================================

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


# ============================================================
# 3. PARAMETER DASAR SIMULASI
# ============================================================

BASE_CONFIG = {
    "dt": config.DT,
    "simulation_time": 2.0,

    "rho": config.RHO,
    "mu": config.MU,
    "roughness": config.ROUGHNESS,

    "gravity": config.G,
    "upstream_head": config.INITIAL_HEAD,

    "friction_model": "vardy_brown"
}


# ============================================================
# 4. FUNGSI MENJALANKAN SATU SKENARIO
# ============================================================

def run_case(
    experiment_name,
    case_name,
    flow_rate,
    closing_time
):

    # Kondisi awal aliran
    initial_conditions = create_initial_conditions(
        pipe1,
        pipe2,
        flow_rate,
        config.INITIAL_HEAD,
        config.RHO,
        config.MU,
        config.ROUGHNESS,
        config.G
    )

    # Konfigurasi skenario
    simulation_config = dict(
        BASE_CONFIG,
        closing_time=float(closing_time)
    )

    # Menjalankan simulasi MOC
    result = solve_moc(
        pipe1,
        pipe2,
        initial_conditions,
        simulation_config
    )

    # Mengambil hasil simulasi
    pressure = np.asarray(
        result["pressure_change_bar"]
    )

    time = np.asarray(
        result["time"]
    )

    # Menghitung parameter hasil
    maximum_pressure = float(
        np.max(pressure)
    )

    minimum_pressure = float(
        np.min(pressure)
    )

    maximum_absolute_pressure = float(
        np.max(np.abs(pressure))
    )

    peak_to_peak = (
        maximum_pressure - minimum_pressure
    )

    # Menyusun ringkasan satu skenario
    summary = {

        "experiment": experiment_name,

        "case": case_name,

        "flow_m3_s": flow_rate,

        "flow_L_h": flow_rate * 3_600_000,

        "closing_time_s": closing_time,

        "initial_velocity_pipe1_m_s":
            initial_conditions["velocity_initial1"],

        "initial_velocity_pipe2_m_s":
            initial_conditions["velocity_initial2"],

        "max_pressure_change_bar":
            maximum_pressure,

        "min_pressure_change_bar":
            minimum_pressure,

        "max_abs_pressure_change_bar":
            maximum_absolute_pressure,

        "peak_to_peak_bar":
            peak_to_peak,

        "n_time_steps": len(time)
    }

    # Menyimpan hasil tekanan terhadap waktu
    result_dataframe = pd.DataFrame({

        "time_s": time,

        "pressure_change_bar": pressure

    })

    output_file = (
        OUTPUT_DIR /
        f"{experiment_name}_{case_name}.csv"
    )

    result_dataframe.to_csv(
        output_file,
        index=False
    )

    # Menampilkan hasil skenario
    print(
        f"{experiment_name:18s} "
        f"{case_name:10s} | "
        f"Pmax = {maximum_pressure:.4f} bar | "
        f"Pmin = {minimum_pressure:.4f} bar | "
        f"Peak-to-peak = {peak_to_peak:.4f} bar"
    )

    return summary, time, pressure


# ============================================================
# 5. EKSPERIMEN A: VARIASI DEBIT AWAL
# ============================================================

print("\n" + "=" * 65)
print("EKSPERIMEN A: PENGARUH DEBIT AWAL")
print("=" * 65)

flow_variations = [

    ("0.8Q0", 0.8 * config.INITIAL_FLOW),

    ("1.0Q0", 1.0 * config.INITIAL_FLOW),

    ("1.2Q0", 1.2 * config.INITIAL_FLOW)

]

flow_results = []

flow_curves = []

summary_rows = []


for case_name, flow_rate in flow_variations:

    summary, time, pressure = run_case(

        experiment_name="flow_variation",

        case_name=case_name,

        flow_rate=flow_rate,

        closing_time=0.0

    )

    summary_rows.append(summary)

    flow_results.append(summary)

    flow_curves.append(
        (case_name, time, pressure)
    )


# ============================================================
# 6. EKSPERIMEN B: VARIASI WAKTU PENUTUPAN KATUP
# ============================================================

print("\n" + "=" * 65)
print("EKSPERIMEN B: PENGARUH WAKTU PENUTUPAN KATUP")
print("=" * 65)

closing_variations = [

    ("0.05s", 0.05),

    ("0.10s", 0.10),

    ("0.20s", 0.20)

]

closing_results = []

closing_curves = []


for case_name, closing_time in closing_variations:

    summary, time, pressure = run_case(

        experiment_name="closing_variation",

        case_name=case_name,

        flow_rate=config.INITIAL_FLOW,

        closing_time=closing_time

    )

    summary_rows.append(summary)

    closing_results.append(summary)

    closing_curves.append(
        (case_name, time, pressure)
    )


# ============================================================
# 7. MENYIMPAN TABEL RINGKASAN
# ============================================================

summary_dataframe = pd.DataFrame(
    summary_rows
)

summary_file = (
    OUTPUT_DIR /
    "numerical_experiment_summary.csv"
)

summary_dataframe.to_csv(

    summary_file,

    index=False,

    float_format="%.8g"

)


# ============================================================
# 8. FUNGSI MEMBUAT GRAFIK
# ============================================================

def create_comparison_plot(
    curves,
    filename,
    title
):

    fig, ax = plt.subplots(

        figsize=(10, 5.8),

        constrained_layout=True

    )

    for label, time, pressure in curves:

        ax.plot(

            time,

            pressure,

            label=label,

            linewidth=1.2

        )

    ax.set_xlim(0, 2.0)

    ax.set_xlabel(
        "Waktu, t (s)"
    )

    ax.set_ylabel(
        "Perubahan tekanan, Δp (bar)"
    )

    ax.set_title(title)

    ax.grid(
        True,
        alpha=0.3
    )

    ax.legend(
        title="Variasi"
    )

    output_path = OUTPUT_DIR / filename

    fig.savefig(

        output_path,

        dpi=200

    )

    plt.close(fig)

    print(
        f"Grafik tersimpan: {output_path}"
    )


# ============================================================
# 9. GRAFIK EKSPERIMEN A
# ============================================================

create_comparison_plot(

    curves=flow_curves,

    filename="flow_variation.png",

    title=(
        "Pengaruh Debit Awal "
        "terhadap Tekanan Water Hammer"
    )

)


# ============================================================
# 10. GRAFIK EKSPERIMEN B
# ============================================================

create_comparison_plot(

    curves=closing_curves,

    filename="closing_variation.png",

    title=(
        "Pengaruh Waktu Penutupan Katup "
        "terhadap Tekanan Water Hammer"
    )

)


# ============================================================
# 11. MENAMPILKAN RINGKASAN AKHIR
# ============================================================

print("\n" + "=" * 65)

print("RINGKASAN HASIL EKSPERIMEN NUMERIK")

print("=" * 65)

print(
    summary_dataframe.to_string(
        index=False
    )
)

print("\n" + "=" * 65)

print("EKSPERIMEN NUMERIK SELESAI")

print("=" * 65)

print(
    f"\nSeluruh hasil tersimpan di:\n{OUTPUT_DIR}"
)

print(
    "\nModel gesekan: Vardy-Brown"
)

print(
    "Durasi setiap skenario: 2.0 detik"
)
