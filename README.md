# ♻️ Waste Classification AI Platform

Aplikasi web klasifikasi jenis sampah cerdas berbasis kecerdasan buatan (*Computer Vision & Deep Learning*). Pengguna dapat mengunggah foto sampah, lalu sistem akan mendeteksi kategori sampah, memberikan *confidence score*, menampilkan rekomendasi tempat sampah sesuai standar lingkungan hidup, serta mencatat riwayat pemilahan ke database SQLite.

---

## 🛠️ Tech Stack

- **Backend**: Python 3.10+, FastAPI, Uvicorn
- **AI / Machine Learning**: TensorFlow / Keras (mendukung format `.h5` atau `SavedModel`)
- **Database**: SQLite dengan SQLAlchemy ORM
- **Frontend**: React 18, Vite, Tailwind CSS
- **Icon / Styling**: Modern Eco-Green Theme, Glassmorphism, CSS Custom Utilities

---

## 📁 Struktur Direktori

```text
tubes/
├── backend/
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py              # Entrypoint FastAPI, CORS, Routing
│   │   ├── model_service.py     # Pemuatan model Keras, Preprocessing, Inferensi & Fallback
│   │   ├── database.py          # Konfigurasi SQLite & SQLAlchemy Model
│   │   └── schemas.py           # Pydantic Schemas Request/Response
│   ├── models/
│   │   ├── README.md            # Panduan peletakan file waste_model.h5
│   │   └── waste_model.h5       # (Opsional) File model hasil training Anda
│   ├── .env                     # File konfigurasi environment variabel backend
│   ├── .env.example             # Contoh template environment variabel
│   ├── predictions.db           # File database SQLite (dibuat otomatis saat startup)
│   └── requirements.txt         # Dependensi Python
│
├── frontend/
│   ├── public/
│   │   └── favicon.svg
│   ├── src/
│   │   ├── components/
│   │   │   ├── Navbar.jsx            # Header & status koneksi backend
│   │   │   ├── ImageUploader.jsx     # Drag & Drop, file picker, preview & 1-click preset
│   │   │   ├── PredictionResult.jsx  # Kartu hasil prediksi, confidence bar & tips 3R
│   │   │   ├── PredictionHistory.jsx # Tabel riwayat prediksi SQLite
│   │   │   └── ClassGuide.jsx        # Panduan 6 kategori sampah
│   │   ├── services/
│   │   │   └── api.js                # HTTP Client ke API backend FastAPI
│   │   ├── App.jsx                   # State management utama
│   │   ├── index.css                 # Tailwind directives & eco-green styling
│   │   └── main.jsx
│   ├── .env                     # File konfigurasi environment variabel frontend
│   ├── .env.example             # Contoh template environment variabel frontend
│   ├── index.html
│   ├── package.json
│   ├── vite.config.js
│   ├── tailwind.config.js
│   └── postcss.config.js
│
└── README.md                         # Dokumentasi panduan lengkap
```

---

## 🚀 Cara Menjalankan Aplikasi

### 1. Menjalankan Backend (FastAPI)

Buka terminal di folder `backend/`:

```bash
cd backend

# Buat virtual environment (opsional namun sangat disarankan)
python -m venv venv

# Aktivasi virtual environment:
# Windows (PowerShell):
.\venv\Scripts\Activate.ps1
# Windows (CMD):
.\venv\Scripts\activate.bat
# Linux/macOS:
source venv/bin/activate

# Install dependensi backend
pip install -r requirements.txt

# Jalankan server FastAPI
uvicorn app.main:app --reload --port 8000
```

Backend akan aktif di:
- **API Server**: `http://localhost:8000`
- **Swagger Interactive API Docs**: `http://localhost:8000/docs`
- **ReDoc API Docs**: `http://localhost:8000/redoc`

---

### 2. Menjalankan Frontend (React + Vite + Tailwind)

Buka terminal baru di folder `frontend/`:

```bash
cd frontend

# Install dependensi frontend
npm install

# Jalankan dev server Vite
npm run dev
```

Frontend akan aktif di:
- **Web App**: `http://localhost:5173`

---

### 3. Menjalankan Aplikasi Mobile (Flutter)

Buka terminal baru di folder `mobile/`:

```bash
cd mobile

# Mengunduh dependensi
flutter pub get

# Jalankan pada target device (Emulator / HP Fisik / Windows)
flutter run
```

> **Tips Konfigurasi IP pada Mobile App:**
> - Jika menggunakan **Android Emulator**, gunakan Base URL: `http://10.0.2.2:8000`
> - Jika menggunakan **HP Fisik Android** melalui Wi-Fi, gunakan Base URL: `http://192.168.x.x:8000` (sesuaikan IP laptop)
> - Pengaturan ini dapat diubah dan diuji langsung melalui menu **Pengaturan** di dalam aplikasi mobile.

---

## 🧠 Cara Menggunakan Model Sendiri (.h5)

Sistem sudah dirancang sangat fleksibel dan siap menerima model Anda sendiri:

1. Letakkan file model `.h5` hasil training Anda ke dalam direktori:
   ```
   backend/models/waste_model.h5
   ```
2. Pastikan ukuran input gambar model Anda adalah `(224, 224, 3)` dengan normalisasi `[0.0, 1.0]`. Jika dimensi input Anda berbeda (misal `150x150` atau `299x299`), cukup ubah variabel `TARGET_IMAGE_SIZE` pada file:
   [backend/app/model_service.py](file:///d:/semester%207/tubes/backend/app/model_service.py).
3. Urutan kelas default adalah 6 kelas:
   ```python
   WASTE_CLASSES = ["Cardboard", "Glass", "Metal", "Organic", "Paper", "Plastic"]
   ```
   Jika model Anda menggunakan urutan kelas atau nama kelas yang berbeda, sesuaikan urutan list `WASTE_CLASSES` di [backend/app/model_service.py](file:///d:/semester%207/tubes/backend/app/model_service.py).

> **💡 Catatan Menarik (Zero-Configuration Fallback):**
> Jika Anda belum melatih model atau file `.h5` belum diletakkan, backend memiliki **Simulated Vision Heuristic Engine** cerdas. Aplikasi dapat langsung dites seketika dengan hasil prediksi yang realistis dan edukatif!

---

## 📡 Dokumentasi Endpoint REST API

### 1. `POST /predict`
Mengunggah foto sampah untuk diklasifikasikan.

- **Content-Type**: `multipart/form-data`
- **Body**: `file` (File gambar: JPG, PNG, atau WEBP, maks 10MB)

#### Contoh Response JSON:
```json
{
  "success": true,
  "predicted_class": "Plastic",
  "confidence": 0.9682,
  "confidence_percentage": "96.8%",
  "all_predictions": [
    {
      "class_name": "Plastic",
      "probability": 0.9682,
      "percentage": 96.82
    },
    {
      "class_name": "Metal",
      "probability": 0.0151,
      "percentage": 1.51
    },
    {
      "class_name": "Glass",
      "probability": 0.0094,
      "percentage": 0.94
    },
    {
      "class_name": "Paper",
      "probability": 0.0041,
      "percentage": 0.41
    },
    {
      "class_name": "Cardboard",
      "probability": 0.0021,
      "percentage": 0.21
    },
    {
      "class_name": "Organic",
      "probability": 0.0011,
      "percentage": 0.11
    }
  ],
  "details": {
    "bin_color": "#f59e0b",
    "bin_name": "Tempat Sampah Anorganik Plastik (Kuning)",
    "bin_icon": "🟡",
    "degradation_time": "20 - 450 Tahun",
    "recycling_tips": [
      "Kosongkan sisa cairan dan bilas sebentar.",
      "Buka tutup botol dan lepaskan label kemasan plastik.",
      "Remas botol hingga pipih untuk memaksimalkan kapasitas tempat daur ulang."
    ],
    "carbon_impact": "0.18 kg CO₂ dihemat per botol PET",
    "is_recyclable": true
  },
  "message": "Klasifikasi berhasil diproses.",
  "timestamp": "2026-09-06 11:15:30"
}
```

---

### 2. `GET /history`
Mengambil data riwayat prediksi tersimpan dari database SQLite.

- **Query Parameters**: `limit` (default: 20)

#### Contoh Response JSON:
```json
{
  "success": true,
  "total": 1,
  "items": [
    {
      "id": 1,
      "filename": "botol_aqua.jpg",
      "predicted_class": "Plastic",
      "confidence": 0.9682,
      "confidence_percentage": "96.8%",
      "created_at": "2026-09-06 11:15:30",
      "details": {
        "bin_color": "#f59e0b",
        "bin_name": "Tempat Sampah Anorganik Plastik (Kuning)",
        "bin_icon": "🟡",
        "degradation_time": "20 - 450 Tahun",
        "recycling_tips": [
          "Kosongkan sisa cairan dan bilas sebentar.",
          "Buka tutup botol dan lepaskan label kemasan plastik.",
          "Remas botol hingga pipih untuk memaksimalkan kapasitas tempat daur ulang."
        ],
        "carbon_impact": "0.18 kg CO₂ dihemat per botol PET",
        "is_recyclable": true
      }
    }
  ]
}
```

---

### 3. `DELETE /history`
Menghapus seluruh riwayat klasifikasi di SQLite.

#### Contoh Response JSON:
```json
{
  "success": true,
  "message": "Berhasil menghapus 1 data riwayat klasifikasi."
}
```

---

### 4. `GET /classes`
Mengambil daftar 6 kelas sampah beserta panduan dan warnanya.

#### Contoh Response JSON:
```json
[
  {
    "class_name": "Cardboard",
    "display_name": "Sampah Cardboard",
    "description": "Karton, kardus pembungkus paket, dan boks bergelombang.",
    "bin_color": "#d97706",
    "bin_name": "Wadah Kertas / Karton (Cokelat/Biru)",
    "icon": "📦"
  },
  {
    "class_name": "Organic",
    "display_name": "Sampah Organic",
    "description": "Sisa makanan, kulit buah, sayuran, dan dedaunan.",
    "bin_color": "#10b981",
    "bin_name": "Tempat Sampah Organik (Hijau)",
    "icon": "🟢"
  }
]
```

---

## 🎨 Fitur Antarmuka Pengguna (Frontend)

1. **Modern Eco-Theme**: Warna hijau lingkungan modern (`Emerald`, `Forest Dark`, `Teal`) dengan aksen glassmorphism.
2. **Drag and Drop Uploader**: Drag file langsung ke area dropzone dengan indikator visual aktif.
3. **Instant Preview**: Menampilkan foto sebelum dianalisis dengan tombol reset/ganti gambar.
4. **1-Click Preset Samples**: Galeri 6 tombol preset sampel (Plastic, Organic, Cardboard, Metal, Glass, Paper) untuk pengujian langsung tanpa perlu mencari file foto di komputer.
5. **Detailed Result Dashboard**:
   - Badge nama kelas sampah dengan warna sesuai wadah pemilahan.
   - Angka persentase keyakinan model dan progress bar animasi.
   - Grafik perbandingan probabilitas seluruh kelas.
   - Rekomendasi wadah tempat sampah (Kuning, Hijau, Biru, Cokelat, Abu-abu, Cyan).
   - Metrik waktu penguraian dan estimasi pencegahan emisi karbon $CO_2$.
   - Panduan 3 langkah daur ulang praktis.
6. **Riwayat SQLite Terintegrasi**: Tabel riwayat prediksi otomatis tersinkronisasi dengan database backend.
7. **Responsif**: Tampilan rapi dan nyaman digunakan baik di layar desktop, tablet, maupun smartphone.
