# WasteAI Mobile – Aplikasi Flutter Klasifikasi Sampah Cerdas

Aplikasi mobile berbasis **Flutter** yang terhubung langsung dengan backend FastAPI dan model Deep Learning TensorFlow/Keras untuk klasifikasi 6 jenis sampah secara real-time.

---

## 📱 Fitur Utama

1. **Ambil Foto & Pemotongan (Kamera + Cropper)**:
   - Ambil foto langsung dari kamera HP atau galeri foto (`image_picker`).
   - Fitur pangkas/crop gambar sebelum dikirim ke AI (`image_cropper`).
   - Fitur Quick 1-Click Test Samples untuk kemudahan pengujian tanpa kamera.

2. **Deteksi & Klasifikasi AI**:
   - Terintegrasi dengan endpoint FastAPI `POST /predict`.
   - Menampilkan badge kategori sampah, tingkat keyakinan (*confidence percentage*), rekomendasi warna tempat sampah, estimasi waktu dekomposisi hayati, serta panduan 3R (*Reduce, Reuse, Recycle*).
   - Menampilkan visualisasi breakdown probabilitas seluruh 6 kelas sampah (*Cardboard, Glass, Metal, Paper, Plastic, Organic*).

3. **Panduan Pemilahan Sampah (Class Guide)**:
   - Informasi lengkap 6 jenis tempat sampah, estimasi penguraian, contoh sampah, dan tips daur ulang.

4. **Riwayat Pemilahan (History)**:
   - Menampilkan daftar scan sebelumnya yang tersimpan di database SQLite backend.
   - Fitur pencarian, penyaringan, dan pembersihan riwayat.

5. **Pengaturan IP Server & Akun**:
   - Penggantian Base URL backend secara dinamis langsung dari layar aplikasi:
     - `http://10.0.2.2:8000` (untuk Android Emulator)
     - `http://localhost:8000` atau `http://127.0.0.1:8000` (untuk Desktop Windows testing)
     - `http://192.168.x.x:8000` (untuk HP Android Fisik via Wi-Fi satu jaringan)
   - Tombol Uji Koneksi Server dengan ping real-time.
   - Manajemen Autentikasi Pengguna (Login & Registrasi dengan token JWT).

---

## 🚀 Cara Menjalankan

### 1. Pastikan Backend FastAPI Sedang Berjalan
```bash
cd backend
uvicorn app.main:app --reload --port 8000
```

### 2. Jalankan Aplikasi Mobile (Flutter)
Buka terminal baru di folder `mobile/`:

```bash
cd mobile

# Mengunduh dependensi
flutter pub get

# Jalankan pada perangkat yang tersedia (Android Emulator / Device / Windows)
flutter run
```

Untuk memilih target device spesifik:
```bash
# Lihat daftar perangkat yang terdeteksi
flutter devices

# Jalankan pada target tertentu, contoh:
flutter run -d windows
# atau
flutter run -d emulator-5554
```
