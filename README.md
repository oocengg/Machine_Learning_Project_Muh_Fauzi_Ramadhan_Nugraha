# Segmentasi Pelanggan Ritel Daring dengan K-Means pada Fitur RFM

Proyek individu mata kuliah Pembelajaran Mesin, Magister Teknik Informatika Universitas Hasanuddin.
Muh. Fauzi Ramadhan Nugraha (D082261017).

Pelanggan dataset Online Retail II dikelompokkan berdasarkan Recency, Frequency, dan Monetary (RFM) agar tim pemasaran dapat memilih promosi untuk tiap kelompok. Data dibagi berdasarkan waktu (titik potong latih 1 Desember 2010, titik potong uji 1 Juni 2011), lalu belanja enam bulan sesudah titik potong digunakan untuk membaca segmen.

## Hasil utama

| Model | Silhouette latih | Silhouette uji | ARI (20 sub-sampel 80%) |
|---|---|---|---|
| Baseline aturan RFM (6 segmen) | 0,172 | 0,217 | - |
| GMM `diag`, k = 3 | 0,258 | - | 0,980 |
| **K-Means, log1p + standardisasi, k = 4 (final)** | **0,340** | **0,376** | **0,955** |

Empat segmen yang terbentuk adalah Pelanggan andalan, Pelanggan rutin, Pendatang baru, dan Lama tidak kembali. Pelanggan andalan mencakup 17% pelanggan, tetapi menyumbang 64% belanja.

## Struktur folder

| Folder | Isi |
|---|---|
| `notebooks/` | Notebook final `..._ProyekML_kode.ipynb` |
| `outputs/figures/`, `outputs/tables/` | Grafik dan tabel yang dibuat ulang oleh notebook |
| `laporan/` | Laporan akhir (PDF dan DOCX) beserta sumbernya di `laporan/sumber/` |
| `slides/progres_P13/` | Slide progres Pertemuan 13 |
| `slides/final_P15/` | Slide presentasi akhir Pertemuan 15 (HTML, buka di peramban, dan PDF) |
| `slides/upload_P15/` | Slide yang diunggah setelah presentasi: sampai baseline, sampai diagnosis K-Means, dan versi final (PPTX dan PDF) |
| `data/raw/` | Tempat dataset mentah (tidak disertakan) |

## Menjalankan ulang

1. Unduh `online_retail_II.xlsx` dari [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii), lalu simpan di `data/raw/online_retail_II.xlsx`.
2. Buat lingkungan Python dan pasang pustaka:

   ```bash
   uv venv .venv && uv pip install -p .venv/bin/python -r requirements.txt
   .venv/bin/python -m ipykernel install --user --name proyek-ml-retail --display-name "Proyek ML Retail (.venv)"
   ```

3. Buka notebook dengan kernel "Proyek ML Retail (.venv)", lalu jalankan Restart & Run All. Satu kali jalan membutuhkan sekitar 3 menit. Folder `data/processed/` dibuat otomatis oleh notebook.

Seed acak ditetapkan di bagian 1.2 notebook. Versi yang digunakan saat pengujian: Python 3.14.7, pandas 3.1.1, NumPy 2.5.4, scikit-learn 1.9.1, dan matplotlib 3.11.2.

## Membuat ulang laporan

Dari folder ini:

```bash
typst compile --root . laporan/sumber/laporan.typ "laporan/D082261017_Muh Fauzi Ramadhan Nugraha_ProyekML.pdf"
python3 laporan/sumber/buat_docx.py
```

## Data

Chen, D. (2019). Online Retail II [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D (lisensi CC BY 4.0).
