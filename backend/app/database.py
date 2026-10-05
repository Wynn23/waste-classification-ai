"""
Database Module menggunakan SQLite & SQLAlchemy
Menyimpan data pengguna dan riwayat klasifikasi sampah
"""

import os
import json
from datetime import datetime
from typing import Optional, List
from sqlalchemy import create_engine, Column, Integer, String, Float, Text, DateTime, ForeignKey, inspect, text
from sqlalchemy.orm import declarative_base, sessionmaker, Session, relationship
from pathlib import Path

# Coba muat konfigurasi dari file .env
try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass

# Path database SQLite lokal default
BASE_DIR = Path(__file__).resolve().parent.parent
DEFAULT_DB_PATH = BASE_DIR / "predictions.db"
DATABASE_URL = os.getenv("DATABASE_URL", f"sqlite:///{DEFAULT_DB_PATH}")

engine = create_engine(
    DATABASE_URL, 
    connect_args={"check_same_thread": False} if "sqlite" in DATABASE_URL else {}
)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()


class User(Base):
    """Model Tabel Pengguna (Users)"""
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True, nullable=False)
    email = Column(String(120), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=False)
    full_name = Column(String(100), nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relasi ke riwayat klasifikasi
    predictions = relationship("PredictionRecord", back_populates="user", cascade="all, delete-orphan")


class PredictionRecord(Base):
    """Model Tabel Riwayat Klasifikasi Sampah"""
    __tablename__ = "prediction_history"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=True, index=True)
    filename = Column(String(255), nullable=False)
    predicted_class = Column(String(50), nullable=False)
    confidence = Column(Float, nullable=False)
    all_predictions_json = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relasi ke model User
    user = relationship("User", back_populates="predictions")


class RewardProfile(Base):
    """Profil Rewards per User (poin, streak, badge)"""
    __tablename__ = "reward_profiles"

    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), primary_key=True)
    points = Column(Integer, nullable=False, default=0)
    total_earned = Column(Integer, nullable=False, default=0)
    total_scans = Column(Integer, nullable=False, default=0)
    class_counts_json = Column(Text, nullable=False, default="{}")
    streak = Column(Integer, nullable=False, default=0)
    last_scan_date = Column(String(10), nullable=True)
    last_daily_claim = Column(String(10), nullable=True)
    badges_json = Column(Text, nullable=False, default="[]")
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    user = relationship("User", backref="reward_profile")


class PointHistory(Base):
    """Riwayat transaksi poin"""
    __tablename__ = "point_history"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    amount = Column(Integer, nullable=False)
    reason = Column(String(255), nullable=False)
    type = Column(String(20), nullable=False, default="scan")
    meta_json = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)


class Redemption(Base):
    """Penukaran hadiah"""
    __tablename__ = "redemptions"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    reward_id = Column(String(50), nullable=False)
    title = Column(String(120), nullable=False)
    cost = Column(Integer, nullable=False)
    code = Column(String(20), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)


def init_db():
    """Inisialisasi tabel database SQLite dan migrasi otomatis kolom baru jika belum ada"""
    Base.metadata.create_all(bind=engine)

    # Safe auto-migration untuk SQLite: Tambah kolom user_id jika tabel prediction_history sudah ada dari versi lama
    try:
        with engine.connect() as conn:
            inspector = inspect(engine)
            if "prediction_history" in inspector.get_table_names():
                columns = [col["name"] for col in inspector.get_columns("prediction_history")]
                if "user_id" not in columns:
                    conn.execute(text("ALTER TABLE prediction_history ADD COLUMN user_id INTEGER REFERENCES users(id);"))
                    conn.commit()
    except Exception as e:
        print(f"Catatan migrasi SQLite: {e}")


def get_db():
    """Dependency injector untuk session database di route FastAPI"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# =========================================================================
# Query Helpers Pengguna (User)
# =========================================================================

def get_user_by_username(db: Session, username: str) -> Optional[User]:
    """Mencari user berdasarkan username"""
    return db.query(User).filter(User.username == username).first()


def get_user_by_email(db: Session, email: str) -> Optional[User]:
    """Mencari user berdasarkan email"""
    return db.query(User).filter(User.email == email.lower().strip()).first()


def get_user_by_id(db: Session, user_id: int) -> Optional[User]:
    """Mencari user berdasarkan ID"""
    return db.query(User).filter(User.id == user_id).first()


def create_user(db: Session, username: str, email: str, hashed_password: str, full_name: Optional[str] = None) -> User:
    """Membuat pengguna baru"""
    user = User(
        username=username.strip(),
        email=email.lower().strip(),
        hashed_password=hashed_password,
        full_name=full_name.strip() if full_name else None,
        created_at=datetime.utcnow()
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


# =========================================================================
# Query Helpers Riwayat Prediksi
# =========================================================================

def save_prediction(
    db: Session, 
    filename: str, 
    predicted_class: str, 
    confidence: float, 
    all_predictions: list,
    user_id: Optional[int] = None
):
    """Menyimpan hasil klasifikasi ke tabel riwayat dengan user_id opsional"""
    record = PredictionRecord(
        user_id=user_id,
        filename=filename,
        predicted_class=predicted_class,
        confidence=confidence,
        all_predictions_json=json.dumps(all_predictions),
        created_at=datetime.utcnow()
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


def get_recent_history(db: Session, limit: int = 20, user_id: Optional[int] = None) -> List[PredictionRecord]:
    """Mengambil riwayat klasifikasi terbaru (dapat difilter per user_id)"""
    query = db.query(PredictionRecord)
    if user_id is not None:
        query = query.filter(PredictionRecord.user_id == user_id)
    return query.order_by(PredictionRecord.created_at.desc()).limit(limit).all()


def clear_all_history(db: Session, user_id: Optional[int] = None) -> int:
    """Menghapus riwayat klasifikasi (seluruhnya atau milik user tertentu)"""
    query = db.query(PredictionRecord)
    if user_id is not None:
        query = query.filter(PredictionRecord.user_id == user_id)
    num_deleted = query.delete(synchronize_session=False)
    db.commit()
    return num_deleted


# =========================================================================
# Query Helpers Rewards (profil, poin, redeem)
# =========================================================================

def get_or_create_reward_profile(db: Session, user_id: int):
    """Ambil atau buat profil rewards user"""
    profile = db.query(RewardProfile).filter(RewardProfile.user_id == user_id).first()
    if not profile:
        profile = RewardProfile(
            user_id=user_id,
            points=0,
            total_earned=0,
            total_scans=0,
            class_counts_json="{}",
            streak=0,
            last_scan_date=None,
            last_daily_claim=None,
            badges_json="[]",
        )
        db.add(profile)
        db.commit()
        db.refresh(profile)
    return profile


def get_point_history(db: Session, user_id: int, limit: int = 50):
    return db.query(PointHistory).filter(PointHistory.user_id == user_id).order_by(PointHistory.created_at.desc()).limit(limit).all()


def get_redemptions(db: Session, user_id: int, limit: int = 50):
    return db.query(Redemption).filter(Redemption.user_id == user_id).order_by(Redemption.created_at.desc()).limit(limit).all()


def get_leaderboard(db: Session, limit: int = 10):
    """Top user by total_earned"""
    return db.query(RewardProfile).order_by(RewardProfile.total_earned.desc()).limit(limit).all()
