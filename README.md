# WasteAI — Klasifikasi Sampah Berbasis AI & Computer Vision

Aplikasi mobile Flutter untuk memindai sampah dari kamera atau galeri, mengenali materialnya
dengan model deep learning, lalu menampilkan wadah pembuangan, waktu penguraian, tips
penanganan, serta menyimpan riwayat pemilahan ke database.

- **Unduh APK terbaru:** [GitHub Releases](https://github.com/Wynn23/waste-classification-ai/releases/latest)
- **Landing page unduhan:** folder [`landing/`](landing/) (siap deploy ke GitHub Pages)
- **Backend API:** FastAPI + TensorFlow/Keras + SQLite

---

## Pemetaan Kebutuhan TUBES

| Kebutuhan | Implementasi di proyek |
|---|---|
| 1. Clean Architecture Flutter | `mobile/lib/` dipisah menjadi `domain/` (entities + kontrak repository), `data/` (datasource + implementasi repository), dan `presentation/` (screens, widgets, providers, theme). UI tidak memanggil HTTP secara langsung. |
| 2. State Management | `provider` + `ChangeNotifier`: `ScanProvider`, `HistoryProvider`, `AuthProvider`, `SettingsProvider` di `mobile/lib/presentation/providers/`. |
| 3. Komunikasi data Flutter ↔ Backend | REST via `package:http`: `WasteRemoteDataSource` (health, prediksi multipart, riwayat) dan `AuthRemoteDataSource` (login/registrasi/profil) ke FastAPI. |
| 4. Integrasi Artificial Intelligence | `backend/app/model_service.py` memuat model Keras `.h5`, melakukan inferensi, dan mengembalikan probabilitas tiap kelas. |
| 5. Integrasi Computer Vision | Praproses citra (resize, normalisasi), klasifikasi material, preview gambar di aplikasi, pemangkasan gambar, dan pemilihan kamera/galeri. |

---

## Tech Stack

- **Mobile:** Flutter 3.x, Dart 3, Provider, `http`, `image_picker`, `image_cropper`, `shared_preferences`
- **Backend:** Python 3.10+, FastAPI, Uvicorn, SQLAlchemy, SQLite, JWT
- **AI / CV:** TensorFlow / Keras (mendukung `waste_model.h5` atau fallback heuristic)
- **Web frontend:** React 18 + Vite + Tailwind CSS
- **Landing page:** HTML, CSS, JavaScript statis (tanpa build step)
- **CI/CD:** GitHub Actions (build APK, GitHub Release, deploy GitHub Pages)

---

## Struktur Repositori

```text
TUBES/
├─ .github/workflows/
│  ├─ release-apk.yml          # build APK + publish GitHub Release (tag v*)
│  └─ pages.yml                # deploy landing/ ke GitHub Pages
├─ backend/
│  ├─ app/
│  │  ├─ main.py               # routing FastAPI, auth, prediksi, riwayat, rewards
│  │  ├─ model_service.py      # load model Keras, preprocessing, inferensi
│  │  ├─ auth.py               # hash password + JWT
│  │  ├─ database.py           # SQLAlchemy + SQLite
│  │  ├─ rewards_engine.py     # poin, level, badge, katalog hadiah
│  │  └─ schemas.py            # Pydantic schema
│  ├─ models/waste_model.h5
│  ├─ requirements.txt
│  └─ seed_db.py
├─ mobile/
│  └─ lib/
│     ├─ domain/
│     │  ├─ entities/          # PredictionResult, HistoryItem, WasteGuideCategory
│     │  └─ repositories/      # kontrak abstrak (Waste, Auth, Settings)
│     ├─ data/
│     │  ├─ datasources/       # remote API + local storage
│     │  └─ repositories/      # implementasi kontrak domain
│     ├─ presentation/
│     │  ├─ providers/         # state management (Provider)
│     │  ├─ screens/           # Home, Result, Guide, History, Auth, Settings
│     │  ├─ widgets/
│     │  └─ theme/
│     └─ main.dart             # dependency injection + MultiProvider
├─ landing/                    # landing page unduhan APK
│  ├─ index.html
│  ├─ styles.css
│  └─ app.js                   # ambil rilis terbaru dari GitHub API
├─ frontend/                   # web app React (opsional)
└─ README.md
```

---

## Menjalankan Proyek

### 1. Backend FastAPI

```bash
cd backend
python -m venv venv

# Windows PowerShell
.\venv\Scripts\Activate.ps1
# Windows CMD
.\venv\Scripts\activate.bat
# Linux/macOS
source venv/bin/activate

pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

- API: `http://localhost:8000`
- Swagger: `http://localhost:8000/docs`

### 2. Aplikasi Mobile Flutter

```bash
cd mobile
flutter pub get
flutter run
```

### 3. Web Frontend React (opsional)

```bash
cd frontend
npm install
npm run dev
```

### 4. Landing Page

Landing page berupa file statis, tidak perlu build:

```bash
# dari root repositori
python -m http.server 5500 --directory landing
# buka http://localhost:5500
```

---

## Konfigurasi Alamat Backend pada Mobile

Ada tiga cara menentukan base URL backend:

1. **Menu Pengaturan di aplikasi** — ubah `Base URL` atau pilih preset yang tersedia, lalu tekan “Uji koneksi server”.
2. **Default build release** — otomatis memakai backend cloud `https://wasteai-backend-production.up.railway.app`.
   Build debug tetap memakai `http://10.0.2.2:8000` (Emulator Android) atau `http://localhost:8000` (desktop/web).
3. **Saat build APK** — gunakan `--dart-define` untuk override alamat backend:

```bash
flutter build apk --release \
  --dart-define=WASTE_AI_API_BASE_URL="https://api.contoh.com"
```

Nilai `WASTE_AI_API_BASE_URL` dibaca oleh `LocalDataSource` dan menjadi default
sebelum pengguna mengubahnya di menu Pengaturan. Jika tidak diisi, build release
memakai alamat backend cloud di atas.

---

## Alur AI & Computer Vision

1. Pengguna memilih foto dari kamera/galeri (opsional dipangkas dengan `image_cropper`).
2. `ScanProvider` menyimpan gambar dan memanggil `WasteRepository.predictWaste(...)`.
3. `WasteRemoteDataSource` mengirim `multipart/form-data` ke `POST /predict`.
4. Backend memvalidasi file, membaca byte gambar, lalu `model_service` melakukan:
   - decode gambar → resize ke ukuran input model,
   - normalisasi piksel,
   - inferensi model Keras,
   - pemetaan probabilitas ke 12 kelas material.
5. Respons berisi kelas terprediksi, confidence, seluruh probabilitas, dan metadata wadah.
6. `ScanProvider` memperbarui state, lalu `ResultScreen` menampilkan hasil.
7. Riwayat disimpan di SQLite dan dapat dimuat kembali lewat `HistoryProvider`.

Jika `waste_model.h5` belum tersedia, backend memakai *simulated vision heuristic engine*
agar aplikasi tetap dapat didemokan.

---

## Endpoint Backend Utama

| Method | Endpoint | Fungsi |
|---|---|---|
| `GET` | `/` | Status server dan status model |
| `POST` | `/predict` | Klasifikasi gambar (multipart `file`) |
| `GET` | `/history?limit=50` | Riwayat prediksi |
| `DELETE` | `/history` | Hapus riwayat |
| `GET` | `/classes` | Daftar kelas dan panduan |
| `POST` | `/auth/register` | Registrasi pengguna |
| `POST` | `/auth/login` | Login pengguna |
| `GET` | `/auth/me` | Profil pengguna aktif |
| `GET` | `/rewards/me` | Profil poin dan badge |
| `POST` | `/rewards/daily-claim` | Klaim bonus harian |
| `POST` | `/rewards/redeem` | Tukar poin |

---

## Clean Architecture & State Management

```text
Presentation (screens/widgets/providers)
        │  memakai
        ▼
Domain (entities + abstract repositories)
        ▲  diimplementasikan oleh
        │
Data (datasources + repository implementations)
        │
        ▼
Backend FastAPI / Local Storage
```

- **Entities** tidak bergantung pada Flutter widget atau HTTP.
- **Repository** menjadi kontrak; mudah diganti mock saat pengujian.
- **Provider** menjadi satu-satunya sumber state yang dibaca UI.
- Dependency dibuat sekali di `main.dart` melalui `MultiProvider`, sehingga layar tidak
  lagi membuat instance service sendiri.

---

## GitHub Release & Unduhan APK

Workflow [`release-apk.yml`](.github/workflows/release-apk.yml) akan:

1. menjalankan `flutter analyze` dan `flutter test`,
2. membangun `app-release.apk`,
3. mengganti nama menjadi `WasteAI-<tag>.apk`,
4. mengunggah APK sebagai aset GitHub Release,
5. menghasilkan release notes otomatis.

### Membuat rilis baru

```bash
git tag v1.0.0
git push origin v1.0.0
```

Setelah workflow selesai, APK tersedia di:

```text
https://github.com/Wynn23/waste-classification-ai/releases/latest
```

### Secret opsional

Tambahkan repository secret/variable **`API_BASE_URL`** (atau variable **`VITE_API_URL`**)
di Settings → Secrets and variables → Actions agar APK yang dirilis memakai alamat backend
tertentu. Jika semuanya kosong, workflow memakai backend cloud
`https://wasteai-backend-production.up.railway.app`, sehingga APK rilis tetap langsung online.

### Build lokal

```bash
cd mobile
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

> Catatan: build release saat ini memakai signing default Flutter (debug key). Untuk
> distribusi publik, konfigurasikan keystore release di `android/app/build.gradle.kts`.

---

## Landing Page & GitHub Pages

Landing page di [`landing/`](landing/) menampilkan tombol unduh yang otomatis mengambil
aset `.apk` dari GitHub Releases terbaru melalui GitHub API. Jika API gagal atau belum ada
APK, tombol diarahkan ke halaman Releases.

Workflow [`pages.yml`](.github/workflows/pages.yml) men-deploy folder `landing/` ke GitHub Pages.

Aktifkan sekali di GitHub:

1. Buka **Settings → Pages**.
2. Pada **Build and deployment → Source**, pilih **GitHub Actions**.
3. Jalankan workflow “Deploy landing page” atau push perubahan ke `landing/`.

URL landing page akan berbentuk:

```text
https://<username>.github.io/waste-classification-ai/
```

---

## Pengujian

```bash
cd mobile
flutter analyze
flutter test
```

Test saat ini mencakup `ScanProvider` (sukses/gagal klasifikasi) dan validasi 12 kategori
panduan sampah.

---

## Lisensi & Kredit

Proyek tugas besar semester 7. Dataset/model dilatih terpisah dan diletakkan di
`backend/models/waste_model.h5`.
