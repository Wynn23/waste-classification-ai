"""
FastAPI Backend Application untuk Waste Classification Platform dengan Autentikasi Pengguna & SQLite
"""

import os
import json
from contextlib import asynccontextmanager
from datetime import datetime, date, timedelta
from typing import List, Optional
from fastapi import FastAPI, File, UploadFile, HTTPException, Depends, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session

from .database import (
    init_db, 
    get_db, 
    User,
    RewardProfile,
    PointHistory,
    Redemption,
    get_user_by_username, 
    get_user_by_email, 
    get_user_by_id,
    create_user,
    save_prediction, 
    get_recent_history, 
    clear_all_history,
    get_or_create_reward_profile,
    get_point_history,
    get_redemptions,
    get_leaderboard
)
from .auth import (
    verify_password,
    get_password_hash,
    create_access_token,
    get_current_user,
    get_current_user_optional
)
from .model_service import model_service, WASTE_CLASSES, WASTE_METADATA
from .rewards_engine import (
    LEVELS as REWARD_LEVELS,
    CLASS_POINTS as REWARD_CLASS_POINTS,
    REWARDS_CATALOG,
    BADGES as REWARD_BADGES,
    CATALOG_MAP,
    get_level_info,
    random_code,
    today_str,
    check_badges,
)
from .schemas import (
    UserRegisterRequest,
    UserLoginRequest,
    UserProfileResponse,
    AuthResponse,
    PredictionResponse,
    HistoryListResponse,
    HistoryItem,
    ClassInfo,
    WasteDetail,
    RewardCatalogItem,
    RewardProfileResponse,
    RewardsMeResponse,
    PointHistoryItem,
    RedemptionItem,
    RedeemRequest,
    RedeemResponse,
    LeaderboardEntry,
    LevelInfo
)

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass

ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
MAX_FILE_SIZE_MB = int(os.getenv("MAX_UPLOAD_SIZE_MB", "10"))

# Ambil CORS origins dari .env
cors_env = os.getenv("CORS_ORIGINS", "*")
cors_origins = [orig.strip() for orig in cors_env.split(",") if orig.strip()] if cors_env != "*" else ["*"]

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Event saat startup dan shutdown aplikasi FastAPI"""
    # 1. Inisialisasi Database SQLite & tabel pengguna
    init_db()
    # 2. Muat model TensorFlow / Keras
    model_service.load_model()
    yield

app = FastAPI(
    title="Waste Classification AI API",
    description="Backend FastAPI untuk klasifikasi sampah menggunakan TensorFlow/Keras & SQLite dengan sistem Login Pengguna",
    version="1.1.0",
    lifespan=lifespan
)

# Konfigurasi CORS agar frontend React & Flutter Web dapat mengakses API
app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origins if cors_origins else ["*"],
    allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# =========================================================================
# Auth Routes (Pendaftaran & Login)
# =========================================================================

@app.post("/auth/register", response_model=AuthResponse, status_code=status.HTTP_201_CREATED)
def register_user(req: UserRegisterRequest, db: Session = Depends(get_db)):
    """Pendaftaran pengguna baru"""
    # Cek username sudah dipakai atau belum
    if get_user_by_username(db, req.username):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Username sudah terdaftar. Silakan gunakan username lain."
        )
    
    # Cek email sudah dipakai atau belum
    if get_user_by_email(db, req.email):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email sudah terdaftar. Silakan gunakan email lain atau langsung login."
        )
    
    # Hash password & buat user
    hashed_pwd = get_password_hash(req.password)
    user = create_user(
        db=db,
        username=req.username,
        email=req.email,
        hashed_password=hashed_pwd,
        full_name=req.full_name
    )

    # Generate JWT Token
    access_token = create_access_token(data={"sub": str(user.id), "username": user.username})

    return AuthResponse(
        success=True,
        message=f"Registrasi berhasil! Selamat datang, {user.full_name or user.username}.",
        access_token=access_token,
        token_type="bearer",
        user=UserProfileResponse(
            id=user.id,
            username=user.username,
            email=user.email,
            full_name=user.full_name,
            created_at=user.created_at.strftime("%Y-%m-%d %H:%M:%S")
        )
    )


@app.post("/auth/login", response_model=AuthResponse)
def login_user(req: UserLoginRequest, db: Session = Depends(get_db)):
    """Login pengguna dengan username atau email + password"""
    identifier = req.get_identifier()
    if not identifier:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Username atau email harus diisi."
        )
    
    # Cari user berdasarkan username atau email
    user = get_user_by_username(db, identifier) or get_user_by_email(db, identifier)
    
    if not user or not verify_password(req.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Username/email atau kata sandi tidak valid. Silakan coba lagi."
        )
    
    # Generate JWT Token
    access_token = create_access_token(data={"sub": str(user.id), "username": user.username})

    return AuthResponse(
        success=True,
        message=f"Login berhasil! Selamat datang kembali, {user.full_name or user.username}.",
        access_token=access_token,
        token_type="bearer",
        user=UserProfileResponse(
            id=user.id,
            username=user.username,
            email=user.email,
            full_name=user.full_name,
            created_at=user.created_at.strftime("%Y-%m-%d %H:%M:%S")
        )
    )


@app.get("/auth/me", response_model=UserProfileResponse)
def get_current_user_profile(current_user: User = Depends(get_current_user)):
    """Mengambil informasi profil user yang sedang login"""
    return UserProfileResponse(
        id=current_user.id,
        username=current_user.username,
        email=current_user.email,
        full_name=current_user.full_name,
        created_at=current_user.created_at.strftime("%Y-%m-%d %H:%M:%S")
    )


# =========================================================================
# Root & Information Routes
# =========================================================================

@app.get("/")
def read_root():
    """Status endpoint dan info model"""
    return {
        "app": "Waste Classification AI API",
        "status": "online",
        "model_loaded": model_service.is_custom_model_loaded,
        "classes": WASTE_CLASSES,
        "version": "1.1.0"
    }


# =========================================================================
# Prediction & History Routes
# =========================================================================

@app.post("/predict", response_model=PredictionResponse)
async def predict_waste(
    file: UploadFile = File(..., description="Foto sampah format JPG, PNG, atau WEBP"),
    current_user: Optional[User] = Depends(get_current_user_optional),
    db: Session = Depends(get_db)
):
    """
    Endpoint utama untuk klasifikasi sampah:
    1. Validasi tipe file gambar
    2. Ekstraksi dan preprocessing citra
    3. Inferensi model Keras/TensorFlow
    4. Simpan ke database SQLite (dikaitkan ke user_id jika user sudah login)
    5. Mengembalikan hasil prediksi + rekomendasi pemilahan
    """
    # Validasi nama file dan ekstensi
    if not file.filename:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Nama file tidak boleh kosong."
        )

    ext = os.path.splitext(file.filename)[1].lower()
    if ext not in ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Format file '{ext}' tidak didukung. Harap upload gambar dengan format: {', '.join(ALLOWED_EXTENSIONS)}"
        )

    try:
        # Baca konten file
        contents = await file.read()
        
        # Validasi ukuran (maksimum 10MB)
        if len(contents) > MAX_FILE_SIZE_MB * 1024 * 1024:
            raise HTTPException(
                status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                detail=f"Ukuran file melebihi batas maksimum ({MAX_FILE_SIZE_MB}MB)."
            )

        # Lakukan inferensi via model_service
        predicted_class, confidence, all_predictions = model_service.predict(
            image_bytes=contents,
            filename=file.filename
        )

        # Ambil metadata dan panduan pemilahan untuk kelas yang diprediksi
        details_dict = model_service.get_waste_detail(predicted_class)
        waste_detail = WasteDetail(**details_dict)

        # Simpan riwayat ke database SQLite (dihubungkan dengan user_id jika login)
        save_prediction(
            db=db,
            filename=file.filename,
            predicted_class=predicted_class,
            confidence=confidence,
            all_predictions=all_predictions,
            user_id=current_user.id if current_user else None
        )

        # Beri poin rewards jika user login
        reward_info = None
        if current_user:
            try:
                profile = get_or_create_reward_profile(db, current_user.id)
                base = REWARD_CLASS_POINTS.get(predicted_class, 10)
                bonus = 5 if confidence >= 0.95 else (2 if confidence >= 0.85 else 0)
                amount = base + bonus
                today = today_str()
                # streak handling
                if profile.last_scan_date != today:
                    yesterday = (date.today() - timedelta(days=1)).isoformat()
                    if profile.last_scan_date == yesterday:
                        profile.streak = (profile.streak or 0) + 1
                    elif not profile.last_scan_date:
                        profile.streak = 1
                    else:
                        try:
                            diff = (date.fromisoformat(today) - date.fromisoformat(profile.last_scan_date)).days
                            profile.streak = profile.streak + 1 if diff == 1 else 1
                        except:
                            profile.streak = 1
                    profile.last_scan_date = today
                    # streak bonus at 3 and 7
                    if profile.streak in (3, 7):
                        streak_bonus = min(5 + profile.streak, 15)
                        profile.points += streak_bonus
                        profile.total_earned += streak_bonus
                        db.add(PointHistory(user_id=current_user.id, amount=streak_bonus, reason=f"Bonus streak {profile.streak} hari", type="streak", meta_json=json.dumps({"streak": profile.streak})))
                # class counts
                try:
                    counts = json.loads(profile.class_counts_json or "{}")
                except:
                    counts = {}
                counts[predicted_class] = counts.get(predicted_class, 0) + 1
                profile.class_counts_json = json.dumps(counts)
                profile.points = (profile.points or 0) + amount
                profile.total_earned = (profile.total_earned or 0) + amount
                profile.total_scans = (profile.total_scans or 0) + 1
                # badges check — high_conf if this scan qualifies
                has_high_conf = confidence >= 0.95
                # need redeemed count for badge
                redeemed_cnt = db.query(Redemption).filter(Redemption.user_id == current_user.id).count()
                badges = check_badges(profile, redeemed_cnt, has_high_conf)
                profile.badges_json = json.dumps(badges)
                profile.updated_at = datetime.utcnow()
                db.add(profile)
                db.add(PointHistory(user_id=current_user.id, amount=amount, reason=f"Klasifikasi {predicted_class}" + (f" (+{bonus} bonus)" if bonus else ""), type="scan", meta_json=json.dumps({"class_name": predicted_class, "confidence": confidence})))
                db.commit()
                db.refresh(profile)
                reward_info = {"points_earned": amount, "total_points": profile.points, "streak": profile.streak}
            except Exception as e:
                print(f"Rewards award error: {e}")
                try:
                    db.rollback()
                except:
                    pass

        return PredictionResponse(
            success=True,
            predicted_class=predicted_class,
            confidence=round(confidence, 4),
            confidence_percentage=f"{confidence * 100:.1f}%",
            all_predictions=all_predictions,
            details=waste_detail,
            message="Klasifikasi berhasil diproses.",
            timestamp=datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            reward_points_earned=reward_info["points_earned"] if reward_info else None,
            reward_total_points=reward_info["total_points"] if reward_info else None,
            reward_streak=reward_info["streak"] if reward_info else None,
        )

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Terjadi kesalahan saat memproses gambar: {str(e)}"
        )


@app.get("/history", response_model=HistoryListResponse)
def get_prediction_history(
    limit: int = 50,
    current_user: Optional[User] = Depends(get_current_user_optional),
    db: Session = Depends(get_db)
):
    """
    Mengambil riwayat prediksi dari SQLite.
    Jika user login, otomatis memfilter data milik user tersebut (WHERE user_id = current_user.id).
    Jika user belum login, menampilkan riwayat umum/anonim.
    """
    user_id = current_user.id if current_user else None
    records = get_recent_history(db, limit=limit, user_id=user_id)
    
    items = []
    for r in records:
        details_dict = model_service.get_waste_detail(r.predicted_class)
        items.append(
            HistoryItem(
                id=r.id,
                user_id=r.user_id,
                filename=r.filename,
                predicted_class=r.predicted_class,
                confidence=round(r.confidence, 4),
                confidence_percentage=f"{r.confidence * 100:.1f}%",
                created_at=r.created_at.strftime("%Y-%m-%d %H:%M:%S"),
                details=WasteDetail(**details_dict)
            )
        )
    return HistoryListResponse(
        success=True,
        total=len(items),
        is_authenticated=current_user is not None,
        items=items
    )


@app.delete("/history")
def clear_history(
    current_user: Optional[User] = Depends(get_current_user_optional),
    db: Session = Depends(get_db)
):
    """
    Menghapus riwayat klasifikasi.
    Jika user login, hanya menghapus riwayat milik user tersebut.
    """
    user_id = current_user.id if current_user else None
    deleted = clear_all_history(db, user_id=user_id)
    return {
        "success": True,
        "message": f"Berhasil menghapus {deleted} data riwayat klasifikasi."
    }


@app.get("/classes", response_model=List[ClassInfo])
def get_classes():
    """Mengambil daftar semua kelas sampah yang didukung beserta panduannya"""
    class_list = []
    descriptions = {
        "Cardboard": "Karton, kardus pembungkus paket, dan boks bergelombang.",
        "Glass": "Botol beling, toples kaca, pecahan piring, dan cermin.",
        "Metal": "Kaleng minuman aluminium, kaleng susu, kawat, dan sendok logam.",
        "Organic": "Sisa makanan, kulit buah, sayuran, dan dedaunan.",
        "Paper": "Kertas dokumen HVS, surat kabar, majalah, dan kantong kertas.",
        "Plastic": "Botol air mineral PET, gelas plastik, sedotan, dan wadah deterjen."
    }

    for cls in WASTE_CLASSES:
        meta = model_service.get_waste_detail(cls)
        class_list.append(
            ClassInfo(
                class_name=cls,
                display_name=f"Sampah {cls}",
                description=descriptions.get(cls, "Kategori sampah"),
                bin_color=meta.get("bin_color", "#10b981"),
                bin_name=meta.get("bin_name", "Tempat Sampah"),
                icon=meta.get("bin_icon", "🗑️")
            )
        )
    return class_list


# =========================================================================
# Rewards Routes (poin permanen per akun)
# =========================================================================

def _build_reward_profile_response(db: Session, user: User) -> RewardProfileResponse:
    profile = get_or_create_reward_profile(db, user.id)
    try:
        class_counts = json.loads(profile.class_counts_json or "{}")
    except:
        class_counts = {}
    try:
        badges = json.loads(profile.badges_json or "[]")
    except:
        badges = []
    lvl = get_level_info(profile.points or 0)
    return RewardProfileResponse(
        user_id=user.id,
        points=profile.points or 0,
        total_earned=profile.total_earned or 0,
        total_scans=profile.total_scans or 0,
        class_counts=class_counts,
        streak=profile.streak or 0,
        last_scan_date=profile.last_scan_date,
        last_daily_claim=profile.last_daily_claim,
        badges=badges,
        level=LevelInfo(
            level=lvl["level"],
            title=lvl["title"],
            icon=lvl["icon"],
            min=lvl["min"],
            max=lvl["max"],
            progress=lvl["progress"],
            nextNeed=lvl["nextNeed"],
            next=lvl["next"],
        ),
    )


@app.get("/rewards/catalog", response_model=List[RewardCatalogItem])
def get_rewards_catalog():
    return [RewardCatalogItem(**r) for r in REWARDS_CATALOG]


@app.get("/rewards/leaderboard", response_model=List[LeaderboardEntry])
def get_rewards_leaderboard(limit: int = 10, db: Session = Depends(get_db)):
    top = get_leaderboard(db, limit=min(limit, 50))
    entries = []
    for p in top:
        u = get_user_by_id(db, p.user_id)
        if not u:
            continue
        lvl = get_level_info(p.total_earned or 0)
        entries.append(LeaderboardEntry(
            user_id=u.id,
            username=u.username,
            full_name=u.full_name,
            points=p.points or 0,
            total_earned=p.total_earned or 0,
            total_scans=p.total_scans or 0,
            level_title=lvl["title"],
            level_icon=lvl["icon"],
        ))
    return entries


@app.get("/rewards/me", response_model=RewardsMeResponse)
def get_rewards_me(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    profile_resp = _build_reward_profile_response(db, current_user)
    history = get_point_history(db, current_user.id, limit=50)
    reds = get_redemptions(db, current_user.id, limit=50)
    can_claim = (profile_resp.last_daily_claim != today_str())
    return RewardsMeResponse(
        success=True,
        profile=profile_resp,
        catalog=[RewardCatalogItem(**r) for r in REWARDS_CATALOG],
        badges_detail=REWARD_BADGES,
        point_history=[
            PointHistoryItem(
                id=h.id,
                amount=h.amount,
                reason=h.reason,
                type=h.type,
                meta_json=h.meta_json,
                created_at=h.created_at.strftime("%Y-%m-%d %H:%M:%S") if h.created_at else "",
            ) for h in history
        ],
        redemptions=[
            RedemptionItem(
                id=r.id,
                reward_id=r.reward_id,
                title=r.title,
                cost=r.cost,
                code=r.code,
                created_at=r.created_at.strftime("%Y-%m-%d %H:%M:%S") if r.created_at else "",
            ) for r in reds
        ],
        can_claim_daily=can_claim,
    )


@app.post("/rewards/daily-claim", response_model=RedeemResponse)
def claim_daily_reward(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    profile = get_or_create_reward_profile(db, current_user.id)
    today = today_str()
    if profile.last_daily_claim == today:
        raise HTTPException(status_code=400, detail="Bonus harian sudah diklaim hari ini.")
    amount = 10 + min((profile.streak or 0) * 2, 20)
    profile.points = (profile.points or 0) + amount
    profile.total_earned = (profile.total_earned or 0) + amount
    profile.last_daily_claim = today
    profile.updated_at = datetime.utcnow()
    # badges (reuse)
    redeemed_cnt = db.query(Redemption).filter(Redemption.user_id == current_user.id).count()
    badges = check_badges(profile, redeemed_cnt, False)
    profile.badges_json = json.dumps(badges)
    db.add(profile)
    db.add(PointHistory(user_id=current_user.id, amount=amount, reason="Bonus harian", type="daily", meta_json=json.dumps({"streak": profile.streak})))
    db.commit()
    db.refresh(profile)
    return RedeemResponse(
        success=True,
        message=f"Bonus harian +{amount} poin berhasil diklaim!",
        profile=_build_reward_profile_response(db, current_user),
    )


@app.post("/rewards/redeem", response_model=RedeemResponse)
def redeem_reward_endpoint(req: RedeemRequest, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    reward = CATALOG_MAP.get(req.reward_id)
    if not reward:
        raise HTTPException(status_code=404, detail="Hadiah tidak ditemukan.")
    profile = get_or_create_reward_profile(db, current_user.id)
    if (profile.points or 0) < reward["cost"]:
        raise HTTPException(status_code=400, detail=f"Poin tidak cukup. Butuh {reward['cost']} poin.")
    profile.points = (profile.points or 0) - reward["cost"]
    profile.updated_at = datetime.utcnow()
    code = random_code()
    redemption = Redemption(user_id=current_user.id, reward_id=reward["id"], title=reward["title"], cost=reward["cost"], code=code)
    db.add(redemption)
    db.add(PointHistory(user_id=current_user.id, amount=-reward["cost"], reason=f"Tukar: {reward['title']}", type="redeem", meta_json=json.dumps({"reward_id": reward["id"]})))
    # badges after redeem
    redeemed_cnt = db.query(Redemption).filter(Redemption.user_id == current_user.id).count() + 1
    badges = check_badges(profile, redeemed_cnt, False)
    profile.badges_json = json.dumps(badges)
    db.add(profile)
    db.commit()
    db.refresh(redemption)
    db.refresh(profile)
    return RedeemResponse(
        success=True,
        message=f"Berhasil tukar: {reward['title']} — kode: {code}",
        redemption=RedemptionItem(id=redemption.id, reward_id=redemption.reward_id, title=redemption.title, cost=redemption.cost, code=redemption.code, created_at=redemption.created_at.strftime("%Y-%m-%d %H:%M:%S")),
        profile=_build_reward_profile_response(db, current_user),
    )
