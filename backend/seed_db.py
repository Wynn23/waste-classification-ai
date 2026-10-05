"""
Script Seeder untuk Inisialisasi Tabel & Data Awal Database SQLite
File Target: backend/predictions.db
"""

import sys
from pathlib import Path
import json

# Tambahkan root backend ke sys.path
BASE_DIR = Path(__file__).resolve().parent
sys.path.append(str(BASE_DIR))

from app.database import init_db, SessionLocal, User, PredictionRecord
from app.auth import get_password_hash

def seed_database():
    print("[+] Menginisialisasi tabel database...")
    init_db()
    
    db = SessionLocal()
    try:
        # 1. Tambah Akun ecouser jika belum ada
        eco_user = db.query(User).filter(User.username == "ecouser").first()
        if not eco_user:
            eco_user = User(
                username="ecouser",
                email="ecouser@wasteai.id",
                hashed_password=get_password_hash("admin123"),
                full_name="Eco Warrior"
            )
            db.add(eco_user)
            db.commit()
            db.refresh(eco_user)
            print(f"[OK] Akun ecouser berhasil dibuat (Username: ecouser, Password: admin123, ID: {eco_user.id})")
        else:
            print(f"[INFO] Akun ecouser sudah ada (ID: {eco_user.id}).")

        # 2. Tambah Akun Demo jika belum ada
        demo_user = db.query(User).filter(User.username == "demo_user").first()
        if not demo_user:
            demo_user = User(
                username="demo_user",
                email="demo@wasteai.id",
                hashed_password=get_password_hash("password123"),
                full_name="Pengguna Demo"
            )
            db.add(demo_user)
            db.commit()
            db.refresh(demo_user)
            print(f"[OK] Akun demo berhasil dibuat (Username: demo_user, Password: password123, ID: {demo_user.id})")
        else:
            print(f"[INFO] Akun demo_user sudah ada (ID: {demo_user.id}).")

        # 2. Tambah Sample Riwayat Klasifikasi Sampah jika masih kosong
        hist_count = db.query(PredictionRecord).filter(PredictionRecord.user_id == demo_user.id).count()
        if hist_count == 0:
            sample_records = [
                {
                    "filename": "botol_mineral_pet.jpg",
                    "predicted_class": "Plastic",
                    "confidence": 0.9654,
                    "all_predictions": [
                        {"class_name": "Plastic", "probability": 0.9654, "percentage": 96.5},
                        {"class_name": "Glass", "probability": 0.0210, "percentage": 2.1},
                        {"class_name": "Metal", "probability": 0.0100, "percentage": 1.0},
                    ],
                    "user_id": demo_user.id
                },
                {
                    "filename": "kardus_paket_online.jpg",
                    "predicted_class": "Cardboard",
                    "confidence": 0.9412,
                    "all_predictions": [
                        {"class_name": "Cardboard", "probability": 0.9412, "percentage": 94.1},
                        {"class_name": "Paper", "probability": 0.0450, "percentage": 4.5},
                    ],
                    "user_id": demo_user.id
                },
                {
                    "filename": "kaleng_soda_cola.jpg",
                    "predicted_class": "Metal",
                    "confidence": 0.9180,
                    "all_predictions": [
                        {"class_name": "Metal", "probability": 0.9180, "percentage": 91.8},
                        {"class_name": "Plastic", "probability": 0.0520, "percentage": 5.2},
                    ],
                    "user_id": demo_user.id
                },
                {
                    "filename": "kulit_pisang_dan_jeruk.jpg",
                    "predicted_class": "Organic",
                    "confidence": 0.9825,
                    "all_predictions": [
                        {"class_name": "Organic", "probability": 0.9825, "percentage": 98.3},
                    ],
                    "user_id": demo_user.id
                },
                {
                    "filename": "botol_kecap_beling.jpg",
                    "predicted_class": "Glass",
                    "confidence": 0.8970,
                    "all_predictions": [
                        {"class_name": "Glass", "probability": 0.8970, "percentage": 89.7},
                        {"class_name": "Plastic", "probability": 0.0750, "percentage": 7.5},
                    ],
                    "user_id": demo_user.id
                }
            ]

            for s in sample_records:
                record = PredictionRecord(
                    user_id=s["user_id"],
                    filename=s["filename"],
                    predicted_class=s["predicted_class"],
                    confidence=s["confidence"],
                    all_predictions_json=json.dumps(s["all_predictions"])
                )
                db.add(record)
            
            db.commit()
            print(f"[OK] Berhasil menambahkan {len(sample_records)} sampel data riwayat klasifikasi.")
        else:
            print(f"[INFO] Data riwayat untuk demo_user sudah tersedia ({hist_count} data).")

    finally:
        db.close()

if __name__ == "__main__":
    seed_database()
