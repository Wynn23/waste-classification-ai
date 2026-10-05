# Folder Model AI (TensorFlow / Keras)

Letakkan file model hasil pelatihan Anda di dalam folder ini:

```
backend/
└── models/
    └── waste_model.h5   <-- Letakkan model Anda di sini
```

### Spesifikasi Model:
- **Format file**: `.h5` (Keras HDF5) atau folder `SavedModel` TensorFlow.
- **Nama file default**: `waste_model.h5`
- **Ukuran input gambar**: `(224, 224, 3)` dengan normalisasi `[0, 1]`.
- **Urutan Kelas Output (6 kelas default)**:
  1. `Cardboard`
  2. `Glass`
  3. `Metal`
  4. `Organic`
  5. `Paper`
  6. `Plastic`

> **Catatan**: Jika urutan kelas pada model Anda berbeda, Anda cukup menyesuaikan urutan list `WASTE_CLASSES` di file `backend/app/model_service.py`.

Jika file `waste_model.h5` belum diletakkan, backend secara otomatis berjalan dalam mode **Simulated Vision Heuristic Engine**, sehingga Anda tetap dapat menjalankan dan menguji aplikasi web secara penuh tanpa hambatan!
