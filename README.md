# Pemodelan dan Analisis Water Hammer Menggunakan Metode Karakteristik (MOC)

## Informasi Proyek

**Judul:** Pemodelan dan AnalisisWater Hammer pada Sistem Dua Pipa
Berdiameter Berbeda Menggunakan Metode Karakteristik (MOC):
Pengaruh Debit Awal,Waktu Penutupan Katup, dan Model Gesekan
terhadap Respons Tekanan Transien

**Penulis:**
- Ahmad Haidar Muiz (2042261102)
- Devi Putra Setiawan (2042261107)

**Program Studi:** Teknologi Rekayasa Instrumentasi  
**Departemen:** Departemen TeknIK Instrumentasi  
**Fakultas:** Fakultas Vokasi  
**Institusi:** Institut Teknologi Sepuluh Nopember (ITS)  
**Lokasi:** Surabaya, Indonesia

---

## 1. Gambaran Umum Proyek

Proyek ini membahas pemodelan dan analisis numerik fenomena *water hammer* pada sistem dua pipa yang terhubung secara seri dengan diameter berbeda.

Simulasi dikembangkan menggunakan **Metode Karakteristik (Method of Characteristics/MOC)** untuk menganalisis respons tekanan transien akibat penutupan katup. Implementasi numerik menggunakan Python dan MATLAB untuk melakukan simulasi, menganalisis model gesekan, serta memverifikasi hasil perhitungan.

Penelitian ini mengacu pada studi eksperimental Lewandowski dan Adamkowski (2024).

## 2. Tujuan Penelitian

Tujuan utama proyek ini adalah:

1. Mengembangkan model numerik fenomena *water hammer* pada sistem dua pipa dengan diameter berbeda.
2. Menganalisis respons tekanan transien menggunakan Metode Karakteristik.
3. Membandingkan model gesekan *quasi-steady* dan *unsteady*.
4. Menganalisis pengaruh debit awal dan waktu penutupan katup terhadap perubahan tekanan.
5. Memverifikasi kesesuaian hasil simulasi Python dan MATLAB.
6. Membandingkan hasil simulasi numerik dengan data referensi eksperimen.

## 3. Sistem Fisik dan Parameter

Sistem yang dimodelkan terdiri atas dua pipa yang terhubung secara seri.

| Parameter | Pipa 1 | Pipa 2 |
|---|---:|---:|
| Diameter dalam | 20 mm | 16 mm |
| Panjang pipa | 49,3 m | 58,9 m |
| Kecepatan gelombang referensi | 1223 m/s | 1254 m/s |

Parameter tambahan sistem:

| Parameter | Nilai |
|---|---:|
| Tinggi tekan awal | 119 m |
| Debit awal | 530,1 L/jam |
| Temperatur air | 23 °C |
| Massa jenis air | 998,97 kg/m³ |
| Viskositas dinamis | 0,938 × 10⁻³ Pa·s |
| Kekasaran pipa | 2 × 10⁻⁶ m |

## 4. Metode Numerik

Simulasi numerik menggunakan Metode Karakteristik (MOC), yaitu metode yang mengubah persamaan pengatur aliran transien menjadi persamaan sepanjang garis karakteristik.

Penelitian ini menggunakan dua model gesekan:

- **Gesekan Quasi-Steady:** menggunakan formulasi Darcy–Weisbach.
- **Gesekan Unsteady:** menggunakan model Vardy–Brown.

Kedua model diimplementasikan menggunakan Python dan MATLAB untuk mendukung analisis serta perbandingan hasil komputasi.

## 5. Struktur Repository

```text
Simulasi-Dinamika-Fluida/
│
├── Python/
│   ├── main.py
│   ├── config.py
│   ├── requirements.txt
│   ├── run_numerical_experiments.py
│   └── src/
│       ├── __init__.py
│       ├── geometry.py
│       ├── fluid_properties.py
│       ├── initial_conditions.py
│       ├── boundary_conditions.py
│       ├── friction_models.py
│       └── moc_solver.py
│
├── MATLAB/
│   ├── main_water_hammer.m
│   ├── main_water_hammer_vardy_brown.m
│   ├── friction_vardy_brown.m
│   ├── validate_python_matlab.m
│   └── grafik_validasi_vardy_brown.m
│
├── data/
│   ├── experimental_data.csv
│   └── parameters.csv
│
├── results/
│   ├── matlab_vardy_brown_results.csv
│   ├── pressure_history_quasi_steady.csv
│   ├── pressure_history_vardy_brown.csv
│   ├── python_matlab_comparison.csv
│   └── validation_metrics.csv
│
├── figures/
│   ├── Figure_1_Experimental_Setup.png
│   ├── Figure_2_Vardy_Brown.png
│   ├── Figure_3_Friction_Model_Comparison.png
│   ├── Figure_4_Initial_Flow_Variation.png
│   ├── Figure_5_Valve_Closing_Time_Variation.png
│   └── Figure_6_Python_MATLAB_Verification.png
│
├── paper/
│   ├── main.tex
│   ├── reference.bib
│   └── paper_final.pdf
│
└── README.md
```

### Keterangan Direktori dan File

| Direktori/File | Fungsi |
|---|---|
| `Python/` | Menyimpan program simulasi numerik menggunakan Python. |
| `Python/main.py` | Program utama untuk menjalankan simulasi *water hammer*. |
| `Python/config.py` | Mengatur parameter dan konfigurasi simulasi. |
| `Python/requirements.txt` | Daftar pustaka Python yang diperlukan. |
| `Python/run_numerical_experiments.py` | Menjalankan eksperimen numerik dan variasi parameter. |
| `Python/src/` | Menyimpan modul pemodelan dan penyelesaian numerik. |
| `geometry.py` | Mendefinisikan geometri sistem pipa. |
| `fluid_properties.py` | Mengatur sifat fisik fluida. |
| `initial_conditions.py` | Menentukan kondisi awal simulasi. |
| `boundary_conditions.py` | Mengatur kondisi batas sistem. |
| `friction_models.py` | Mengimplementasikan model gesekan. |
| `moc_solver.py` | Menyelesaikan persamaan menggunakan Metode Karakteristik. |
| `MATLAB/` | Menyimpan program simulasi dan validasi menggunakan MATLAB. |
| `data/` | Menyimpan data eksperimen dan parameter sistem. |
| `results/` | Menyimpan hasil simulasi dan data validasi. |
| `figures/` | Menyimpan grafik dan visualisasi hasil penelitian. |
| `paper/` | Menyimpan dokumen penelitian dan referensi dalam format LaTeX serta PDF. |

## 6. Instalasi dan Menjalankan Program Python

### 6.1 Persyaratan

Pastikan Python dan pip sudah terpasang pada komputer.

Instal seluruh pustaka yang dibutuhkan melalui terminal:

```bash
py -m pip install -r requirements.txt
```

### 6.2 Menjalankan Simulasi

Buka terminal pada direktori `Python`, kemudian jalankan:

```bash
py main.py
```

### 6.3 Memilih Model Gesekan

Model gesekan dapat diatur melalui file `config.py`.

Untuk model *quasi-steady*:

```python
FRICTION_MODEL = "quasi_steady"
```

Untuk model Vardy–Brown:

```python
FRICTION_MODEL = "vardy_brown"
```

Program akan menyimpan hasil simulasi dalam format CSV sesuai direktori keluaran yang telah ditentukan pada konfigurasi.

## 7. Implementasi MATLAB

Folder `MATLAB` berisi kode simulasi numerik dan proses verifikasi.

File utama yang tersedia meliputi:

- `main_water_hammer.m`
- `main_water_hammer_vardy_brown.m`
- `friction_vardy_brown.m`
- `validate_python_matlab.m`
- `grafik_validasi_vardy_brown.m`

Kode tersebut digunakan untuk menjalankan simulasi, menerapkan model gesekan, serta membandingkan hasil perhitungan MATLAB dengan Python.

## 8. Verifikasi dan Validasi

Proyek ini mencakup verifikasi hasil komputasi antara Python dan MATLAB serta perbandingan hasil numerik terhadap data referensi eksperimen.

Parameter evaluasi yang digunakan meliputi:

- *Root Mean Square Error* (RMSE).
- *Mean Absolute Error* (MAE).
- Bias.
- Galat absolut maksimum.
- Koefisien korelasi Pearson.

Data eksperimen referensi diperoleh melalui proses digitalisasi kurva dari publikasi ilmiah. Oleh karena itu, ketidakpastian digitalisasi perlu dipertimbangkan dalam interpretasi hasil validasi.

## 9. Grafik dan Visualisasi

Folder `figures/` memuat gambar instalasi eksperimen, visualisasi model gesekan, variasi parameter simulasi, serta perbandingan hasil komputasi Python dan MATLAB.

Daftar visualisasi yang disediakan meliputi:

1. **Figure 1 – Experimental Setup:** Visualisasi konfigurasi eksperimen sistem dua pipa.
2. **Figure 2 – Vardy–Brown:** Hasil simulasi menggunakan model gesekan Vardy–Brown.
3. **Figure 3 – Friction Model Comparison:** Perbandingan model gesekan *quasi-steady* dan *unsteady*.
4. **Figure 4 – Initial Flow Variation:** Pengaruh variasi debit awal terhadap respons tekanan transien.
5. **Figure 5 – Valve Closing Time Variation:** Pengaruh waktu penutupan katup terhadap perubahan tekanan.
6. **Figure 6 – Python-MATLAB Verification:** Perbandingan hasil komputasi Python dan MATLAB.

## 10. Referensi Ilmiah

Penelitian ini menggunakan tiga publikasi ilmiah sebagai landasan teori, pengembangan model numerik, dan pembanding hasil simulasi.

### 1. Lewandowski dan Adamkowski (2024)

Lewandowski, M., & Adamkowski, A. (2024). Experimental Verification of 1D-Simulation Method of Water Hammer Induced in Two Series-Connected Pipes of Different Diameters: Determination of the Pressure Wave Speed. *Applied Sciences, 14*, 7173.

DOI: https://doi.org/10.3390/app14167173

**Kontribusi terhadap penelitian:** Menjadi referensi utama untuk konfigurasi sistem dua pipa dengan diameter berbeda, parameter fisik, serta data eksperimen yang digunakan sebagai acuan pemodelan dan validasi.

### 2. Ghidaoui dan Mansour (2002)

Ghidaoui, M. S., & Mansour, S. (2002). Efficient Treatment of the Vardy–Brown Unsteady Shear in Pipe Transients. *Journal of Hydraulic Engineering, 128*(1), 102–112.

DOI: https://doi.org/10.1061/(ASCE)0733-9429(2002)128:1(102)

**Kontribusi terhadap penelitian:** Menjadi landasan penerapan model gesekan transien Vardy–Brown dan pendekatan komputasinya dalam penyelesaian persamaan aliran transien menggunakan Metode Karakteristik.

### 3. Kubrak et al. (2022)

Kubrak, M., Kodura, A., Malesińska, A., & Urbanowicz, K. (2022). Water Hammer in Steel–Plastic Pipes Connected in Series. *Water, 14*(19), 3107.

DOI: https://doi.org/10.3390/w14193107

**Kontribusi terhadap penelitian:** Menjadi referensi pembanding mengenai fenomena *water hammer* pada sistem pipa yang terhubung seri, pengaruh perbedaan material pipa, serta karakteristik peredaman tekanan transien.

Ketiga publikasi tersebut digunakan untuk mendukung dasar teori, pemilihan model gesekan, pengembangan simulasi numerik, dan interpretasi hasil penelitian.

## 11. Dokumen Penelitian

Dokumen lengkap penelitian tersedia pada folder `paper/`, yang mencakup:

| Nama File | Keterangan |
|---|---|
| `main.tex` | File sumber LaTeX untuk penulisan penelitian. |
| `reference.bib` | File referensi bibliografi penelitian. |
| `paper_final.pdf` | Dokumen akhir penelitian dalam format PDF. |

Dokumen penelitian mencakup landasan teori, formulasi matematis, pengembangan metode numerik, implementasi simulasi, hasil dan pembahasan, serta verifikasi dan validasi.

---

## Informasi Penelitian

**Topik:** Pemodelan dan Analisis Water Hammer  
**Metode Numerik:** Metode Karakteristik (MOC)  
**Bahasa Pemrograman:** Python dan MATLAB  
**Model Gesekan:** Quasi-Steady dan Vardy–Brown  

**Penulis 1:** Ahmad Haidar Muiz (2042261102)  
**Penulis 2:** Devi Putra Setiawan (2042261107)  

**Program Studi:** Teknologi Rekayasa Instrumentasi  
**Departemen:** Departemen Teknologi Instrumentasi  
**Fakultas:** Fakultas Vokasi  
**Institusi:** Institut Teknologi Sepuluh Nopember (ITS)  
**Lokasi:** Surabaya, Indonesia

---

**Catatan:** Proyek ini mengacu pada studi eksperimental Lewandowski dan Adamkowski (2024). Data eksperimen referensi diperoleh melalui proses digitalisasi kurva dari publikasi ilmiah. Ketidakpastian digitalisasi perlu dipertimbangkan dalam interpretasi hasil perbandingan antara simulasi numerik dan data eksperimen.
