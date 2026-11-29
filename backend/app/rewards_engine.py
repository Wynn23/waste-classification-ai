"""
Rewards Engine — logika poin, level, streak, badge (sinkron dengan frontend rewards.js)
"""
import json
import random
import string
from datetime import datetime, date

LEVELS = [
    {"level": 1, "title": "Pemula Hijau", "min": 0, "max": 99, "icon": "🌱"},
    {"level": 2, "title": "Peduli Lingkungan", "min": 100, "max": 299, "icon": "🌿"},
    {"level": 3, "title": "Pejuang Sampah", "min": 300, "max": 599, "icon": "♻️"},
    {"level": 4, "title": "Pahlawan Eco", "min": 600, "max": 999, "icon": "🌍"},
    {"level": 5, "title": "Legenda WasteAI", "min": 1000, "max": 9999999, "icon": "👑"},
]

CLASS_POINTS = {
    # 12 Kategori Baru
    "battery": 20,
    "biological": 10,
    "brown-glass": 14,
    "cardboard": 12,
    "clothes": 15,
    "green-glass": 14,
    "metal": 14,
    "paper": 12,
    "plastic": 15,
    "shoes": 16,
    "trash": 8,
    "white-glass": 14,
    # Fallback kapital
    "Plastic": 15,
    "Metal": 14,
    "Glass": 14,
    "Cardboard": 12,
    "Paper": 12,
    "Organic": 10,
    "Trash": 8,
}

REWARDS_CATALOG = [
    {"id": "voucher10", "title": "Voucher EcoStore 10%", "desc": "Diskon belanja produk ramah lingkungan", "cost": 100, "icon": "🎟️", "stock": 99, "tag": "Populer"},
    {"id": "pohon1", "title": "Donasi 1 Pohon", "desc": "Kami tanam 1 pohon atas namamu", "cost": 150, "icon": "🌳", "stock": 99, "tag": "Impact"},
    {"id": "totebag", "title": "Totebag Daur Ulang", "desc": "Tas kain limited WasteAI", "cost": 200, "icon": "👜", "stock": 20, "tag": "Merch"},
    {"id": "ewallet10k", "title": "Saldo E-Wallet 10K", "desc": "Dicairkan ke GoPay/OVO/DANA", "cost": 250, "icon": "💳", "stock": 50, "tag": "Cash"},
    {"id": "tumbler", "title": "Tumbler Stainless", "desc": "Botol minum eco 500ml", "cost": 300, "icon": "🧴", "stock": 15, "tag": "Merch"},
    {"id": "pulsa25k", "title": "Pulsa 25K", "desc": "Semua operator", "cost": 400, "icon": "📱", "stock": 30, "tag": "Cash"},
]

BADGES = [
    {"id": "first_scan", "title": "Langkah Pertama", "desc": "Klasifikasi pertama", "icon": "🎯", "need": 1},
    {"id": "scan_5", "title": "Konsisten", "desc": "5x klasifikasi", "icon": "🔥", "need": 5},
    {"id": "scan_10", "title": "Pejuang", "desc": "10x klasifikasi", "icon": "⚡", "need": 10},
    {"id": "scan_25", "title": "Veteran", "desc": "25x klasifikasi", "icon": "🏅", "need": 25},
    {"id": "scan_50", "title": "Legenda", "desc": "50x klasifikasi", "icon": "👑", "need": 50},
    {"id": "streak_3", "title": "3 Hari Beruntun", "desc": "Streak 3 hari", "icon": "📅", "need": 3},
    {"id": "streak_7", "title": "Seminggu Hijau", "desc": "Streak 7 hari", "icon": "🌈", "need": 7},
    {"id": "redeem_first", "title": "Penukar Pertama", "desc": "Tukar hadiah pertama", "icon": "🎁", "need": 1},
    {"id": "plastic_5", "title": "Plastic Hunter", "desc": "5x plastik", "icon": "🧴", "need": 5},
    {"id": "high_conf", "title": "Akurat", "desc": "Confidence ≥95%", "icon": "💎", "need": 1},
]

CATALOG_MAP = {r["id"]: r for r in REWARDS_CATALOG}

def today_str():
    return date.today().isoformat()

def get_level_info(points: int):
    lvl = next((l for l in LEVELS if points >= l["min"] and points <= l["max"]), LEVELS[0])
    nxt = next((l for l in LEVELS if l["min"] > points), None)
    rng = 1 if lvl["max"] >= 9999999 else (lvl["max"] - lvl["min"] + 1)
    progress = 100 if lvl["max"] >= 9999999 else round(((points - lvl["min"]) / rng) * 100)
    return {
        "level": lvl["level"],
        "title": lvl["title"],
        "icon": lvl["icon"],
        "min": lvl["min"],
        "max": lvl["max"],
        "next": nxt,
        "progress": progress,
        "nextNeed": (nxt["min"] - points) if nxt else 0,
    }

def random_code():
    return "WASTE-" + "".join(random.choices(string.ascii_uppercase + string.digits, k=6))

def check_badges(profile, redeemed_count: int = 0, has_high_conf: bool = False):
    """Return set of unlocked badge ids based on profile JSON fields"""
    try:
        class_counts = json.loads(profile.class_counts_json or "{}")
    except:
        class_counts = {}
    try:
        current_badges = set(json.loads(profile.badges_json or "[]"))
    except:
        current_badges = set()

    def add(bid): current_badges.add(bid)

    if profile.total_scans >= 1: add("first_scan")
    if profile.total_scans >= 5: add("scan_5")
    if profile.total_scans >= 10: add("scan_10")
    if profile.total_scans >= 25: add("scan_25")
    if profile.total_scans >= 50: add("scan_50")
    if (profile.streak or 0) >= 3: add("streak_3")
    if (profile.streak or 0) >= 7: add("streak_7")
    if redeemed_count >= 1: add("redeem_first")
    if (class_counts.get("Plastic", 0) >= 5): add("plastic_5")
    if has_high_conf: add("high_conf")

    return list(current_badges)
