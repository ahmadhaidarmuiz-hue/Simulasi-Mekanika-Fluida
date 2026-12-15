
# WATER HAMMER SIMULATION

## Pemodelan dan Analisis Water Hammer pada Sistem Dua Pipa
### Method of Characteristics (MOC)

## 1. Deskripsi Proyek

Proyek ini mengembangkan simulasi fenomena water hammer
pada sistem dua pipa yang terhubung secara seri dengan
diameter berbeda.

Simulasi menggunakan Method of Characteristics (MOC)
untuk menganalisis perubahan tekanan transien akibat
penutupan katup.

Model gesekan yang disediakan:

1. Quasi-Steady Friction (Darcy-Weisbach)
2. Unsteady Friction (Vardy-Brown)

## 2. Referensi Utama

Lewandowski, M., & Adamkowski, A. (2024).

"Experimental Verification of 1D-Simulation Method of
Water Hammer Induced in Two Series-Connected Pipes of
Different Diameters: Determination of the Pressure
Wave Speed."

Applied Sciences, 14, 7173.

https://doi.org/10.3390/app14167173

## 3. Parameter Sistem

| Parameter | Nilai |
|---|---:|
| Diameter pipa 1 | 20 mm |
| Panjang pipa 1 | 49.3 m |
| Diameter pipa 2 | 16 mm |
| Panjang pipa 2 | 58.9 m |
| Initial head | 119 m |
| Initial flow rate | 530.1 L/h |
| Water temperature | 23 °C |
| Water density | 998.97 kg/m³ |
| Dynamic viscosity | 0.938 × 10⁻³ Pa·s |
| Pipe roughness | 2 × 10⁻⁶ m |
| Wave speed pipe 1 | 1223 m/s |
| Wave speed pipe 2 | 1254 m/s |

## 4. Struktur Proyek

```text
WATER_HAMMER_PROJECT/
│
├── main.py
├── config.py
├── README.md
│
├── data/
│   └── experimental_data.csv
│
├── results/
│
└── src/
    ├── __init__.py
    ├── geometry.py
    ├── fluid_properties.py
    ├── initial_conditions.py
    ├── boundary_conditions.py
    ├── friction_models.py
    └── moc_solver.py
```

## 5. Instalasi Dependensi

Pastikan Python dan pip telah terpasang.

Instal dependensi menggunakan:

```bash
py -m pip install numpy numba matplotlib pandas scipy
```

## 6. Menjalankan Simulasi

Buka terminal pada folder utama proyek.

Jalankan:

```bash
py main.py
```

Model gesekan dapat dipilih melalui file `config.py`.

### Quasi-Steady

```python
FRICTION_MODEL = "quasi_steady"
```

### Vardy-Brown

```python
FRICTION_MODEL = "vardy_brown"
```

## 7. Hasil Simulasi

Program menyimpan hasil simulasi dalam folder `results/`.

Hasil utama meliputi:

- Waktu simulasi (s)
- Valve head (m)
- Pressure change (bar)
- Valve velocity (m/s)
- Friction model

## 8. Validasi

Hasil simulasi akan dibandingkan dengan kurva eksperimen
yang didigitasi dari referensi utama.

Parameter evaluasi:

- Root Mean Square Error (RMSE)
- Mean Absolute Error (MAE)
- Bias
- Pearson correlation coefficient

Data digitasi bukan data mentah eksperimen sehingga
ketidakpastian digitasi perlu diperhatikan.

## 9. Catatan Pemodelan

- Kondisi penutupan katup instan digunakan sebagai
  asumsi baseline apabila closing time = 0.
- Grid numerik menggunakan Courant number sebesar 1.
- Kecepatan gelombang numerik mengikuti penyesuaian
  grid berdasarkan dx/dt.
- Rasio viskositas dinding terhadap viskositas laminar
  pada model Vardy-Brown diasumsikan sebesar 1.
- Validasi numerik harus dilakukan sebelum hasil
  digunakan sebagai kesimpulan fisik.

## 10. Status Proyek

Status saat ini: tahap penyusunan dan pemeriksaan
kode simulasi Python.

Hasil validasi dan eksperimen numerik belum dinyatakan
final sebelum pengujian keseluruhan selesai.
