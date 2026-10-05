"""
Pydantic Schemas untuk Waste Classification API & Autentikasi Pengguna
"""

from pydantic import BaseModel, EmailStr, Field
from typing import List, Dict, Optional
from datetime import datetime


# =========================================================================
# Schemas Autentikasi & Pengguna (User)
# =========================================================================

class UserRegisterRequest(BaseModel):
    username: str = Field(..., min_length=3, max_length=50, description="Username minimal 3 karakter")
    email: str = Field(..., description="Alamat email valid")
    password: str = Field(..., min_length=6, description="Password minimal 6 karakter")
    full_name: Optional[str] = Field(None, max_length=100, description="Nama lengkap")


class UserLoginRequest(BaseModel):
    username_or_email: Optional[str] = Field(None, description="Username atau email")
    username: Optional[str] = Field(None, description="Username alternatif")
    password: str = Field(..., description="Password akun")

    def get_identifier(self) -> str:
        return (self.username_or_email or self.username or "").strip()


class UserProfileResponse(BaseModel):
    id: int
    username: str
    email: str
    full_name: Optional[str] = None
    created_at: str

    class Config:
        from_attributes = True


class AuthResponse(BaseModel):
    success: bool = True
    message: str
    access_token: str
    token_type: str = "bearer"
    user: UserProfileResponse


# =========================================================================
# Schemas Klasifikasi & Riwayat Prediksi
# =========================================================================

class ClassProbability(BaseModel):
    class_name: str
    probability: float
    percentage: float


class WasteDetail(BaseModel):
    bin_color: str
    bin_name: str
    bin_icon: str
    degradation_time: str
    recycling_tips: List[str]
    carbon_impact: str
    is_recyclable: bool


class PredictionResponse(BaseModel):
    success: bool = True
    predicted_class: str
    confidence: float
    confidence_percentage: str
    all_predictions: List[ClassProbability]
    details: WasteDetail
    message: Optional[str] = None
    timestamp: str
    reward_points_earned: Optional[int] = None
    reward_total_points: Optional[int] = None
    reward_streak: Optional[int] = None


class HistoryItem(BaseModel):
    id: int
    user_id: Optional[int] = None
    filename: str
    predicted_class: str
    confidence: float
    confidence_percentage: str
    created_at: str
    details: Optional[WasteDetail] = None

    class Config:
        from_attributes = True


class HistoryListResponse(BaseModel):
    success: bool = True
    total: int
    is_authenticated: bool = False
    items: List[HistoryItem]


class ClassInfo(BaseModel):
    class_name: str
    display_name: str
    description: str
    bin_color: str
    bin_name: str
    icon: str


# =========================================================================
# Schemas Rewards (poin, level, katalog, riwayat)
# =========================================================================

class RewardCatalogItem(BaseModel):
    id: str
    title: str
    desc: str
    cost: int
    icon: str
    stock: int
    tag: str


class LevelInfo(BaseModel):
    level: int
    title: str
    icon: str
    min: int
    max: int
    progress: int
    nextNeed: int
    next: Optional[dict] = None


class PointHistoryItem(BaseModel):
    id: int
    amount: int
    reason: str
    type: str
    meta_json: Optional[str] = None
    created_at: str


class RedemptionItem(BaseModel):
    id: int
    reward_id: str
    title: str
    cost: int
    code: str
    created_at: str


class RewardProfileResponse(BaseModel):
    user_id: int
    points: int
    total_earned: int
    total_scans: int
    class_counts: Dict[str, int]
    streak: int
    last_scan_date: Optional[str] = None
    last_daily_claim: Optional[str] = None
    badges: List[str]
    level: LevelInfo


class RewardsMeResponse(BaseModel):
    success: bool = True
    profile: RewardProfileResponse
    catalog: List[RewardCatalogItem]
    badges_detail: List[dict]
    point_history: List[PointHistoryItem]
    redemptions: List[RedemptionItem]
    can_claim_daily: bool


class RedeemRequest(BaseModel):
    reward_id: str = Field(..., description="ID hadiah dari katalog")


class RedeemResponse(BaseModel):
    success: bool = True
    message: str
    redemption: Optional[RedemptionItem] = None
    profile: Optional[RewardProfileResponse] = None


class LeaderboardEntry(BaseModel):
    user_id: int
    username: str
    full_name: Optional[str] = None
    points: int
    total_earned: int
    total_scans: int
    level_title: str
    level_icon: str
