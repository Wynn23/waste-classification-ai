/**
 * Rewards Service - Sistem poin WasteAI (frontend-only, localStorage per user)
 * Poin didapat tiap klasifikasi, streak harian, dan penukaran hadiah.
 */

const STORAGE_PREFIX = 'wasteai_rewards_v1';

// Level definitions
export const LEVELS = [
  { level: 1, title: 'Pemula Hijau', min: 0, max: 99, color: 'emerald', icon: '🌱' },
  { level: 2, title: 'Peduli Lingkungan', min: 100, max: 299, color: 'teal', icon: '🌿' },
  { level: 3, title: 'Pejuang Sampah', min: 300, max: 599, color: 'amber', icon: '♻️' },
  { level: 4, title: 'Pahlawan Eco', min: 600, max: 999, color: 'cyan', icon: '🌍' },
  { level: 5, title: 'Legenda WasteAI', min: 1000, max: Infinity, color: 'violet', icon: '👑' },
];

// Poin per kelas (insentif pilah anorganik yang paling bermasalah)
const CLASS_POINTS = {
  Plastic: 15,
  Metal: 14,
  Glass: 14,
  Cardboard: 12,
  Paper: 12,
  Organic: 10,
  Trash: 8,
};

export const REWARDS_CATALOG = [
  {
    id: 'voucher10',
    title: 'Voucher EcoStore 10%',
    desc: 'Diskon belanja produk ramah lingkungan',
    cost: 100,
    icon: '🎟️',
    stock: 99,
    tag: 'Populer',
  },
  {
    id: 'pohon1',
    title: 'Donasi 1 Pohon',
    desc: 'Kami tanam 1 pohon atas namamu',
    cost: 150,
    icon: '🌳',
    stock: 99,
    tag: 'Impact',
  },
  {
    id: 'totebag',
    title: 'Totebag Daur Ulang',
    desc: 'Tas kain limited WasteAI',
    cost: 200,
    icon: '👜',
    stock: 20,
    tag: 'Merch',
  },
  {
    id: 'ewallet10k',
    title: 'Saldo E-Wallet 10K',
    desc: 'Dicairkan ke GoPay/OVO/DANA',
    cost: 250,
    icon: '💳',
    stock: 50,
    tag: 'Cash',
  },
  {
    id: 'tumbler',
    title: 'Tumbler Stainless',
    desc: 'Botol minum eco 500ml',
    cost: 300,
    icon: '🧴',
    stock: 15,
    tag: 'Merch',
  },
  {
    id: 'pulsa25k',
    title: 'Pulsa 25K',
    desc: 'Semua operator',
    cost: 400,
    icon: '📱',
    stock: 30,
    tag: 'Cash',
  },
];

export const BADGES = [
  { id: 'first_scan', title: 'Langkah Pertama', desc: 'Klasifikasi pertama', icon: '🎯', need: 1 },
  { id: 'scan_5', title: 'Konsisten', desc: '5x klasifikasi', icon: '🔥', need: 5 },
  { id: 'scan_10', title: 'Pejuang', desc: '10x klasifikasi', icon: '⚡', need: 10 },
  { id: 'scan_25', title: 'Veteran', desc: '25x klasifikasi', icon: '🏅', need: 25 },
  { id: 'scan_50', title: 'Legenda', desc: '50x klasifikasi', icon: '👑', need: 50 },
  { id: 'streak_3', title: '3 Hari Beruntun', desc: 'Streak 3 hari', icon: '📅', need: 3 },
  { id: 'streak_7', title: 'Seminggu Hijau', desc: 'Streak 7 hari', icon: '🌈', need: 7 },
  { id: 'redeem_first', title: 'Penukar Pertama', desc: 'Tukar hadiah pertama', icon: '🎁', need: 1 },
  { id: 'plastic_5', title: 'Plastic Hunter', desc: '5x plastik', icon: '🧴', need: 5 },
  { id: 'high_conf', title: 'Akurat', desc: 'Confidence ≥95%', icon: '💎', need: 1 },
];

function storageKey(currentUser) {
  const uid = currentUser?.id ? `user_${currentUser.id}` : 'guest';
  return `${STORAGE_PREFIX}:${uid}`;
}

function todayStr() {
  return new Date().toISOString().slice(0, 10);
}

export function getDefaultState() {
  return {
    points: 0,
    totalEarned: 0,
    totalScans: 0,
    classCounts: {},
    streak: 0,
    lastScanDate: null,
    lastDailyClaim: null,
    history: [],
    redeemed: [],
    badges: [],
  };
}

export function getRewardsState(currentUser) {
  try {
    const raw = localStorage.getItem(storageKey(currentUser));
    if (!raw) return getDefaultState();
    const parsed = JSON.parse(raw);
    return { ...getDefaultState(), ...parsed };
  } catch {
    return getDefaultState();
  }
}

export function saveRewardsState(currentUser, state) {
  localStorage.setItem(storageKey(currentUser), JSON.stringify(state));
}

export function getLevelInfo(points) {
  const lvl = LEVELS.find((l) => points >= l.min && points <= l.max) || LEVELS[0];
  const next = LEVELS.find((l) => l.min > points);
  const range = lvl.max === Infinity ? 1 : lvl.max - lvl.min + 1;
  const progress = lvl.max === Infinity ? 100 : Math.round(((points - lvl.min) / range) * 100);
  return { ...lvl, next, progress, nextNeed: next ? next.min - points : 0 };
}

function addHistoryEntry(state, amount, reason, meta = {}) {
  state.history.unshift({
    id: Date.now() + Math.floor(Math.random() * 1000),
    date: new Date().toLocaleString('id-ID'),
    isoDate: new Date().toISOString(),
    amount,
    reason,
    ...meta,
  });
  if (state.history.length > 100) state.history = state.history.slice(0, 100);
}

function checkBadges(state) {
  const unlocked = new Set(state.badges);
  const add = (id) => unlocked.add(id);

  if (state.totalScans >= 1) add('first_scan');
  if (state.totalScans >= 5) add('scan_5');
  if (state.totalScans >= 10) add('scan_10');
  if (state.totalScans >= 25) add('scan_25');
  if (state.totalScans >= 50) add('scan_50');
  if (state.streak >= 3) add('streak_3');
  if (state.streak >= 7) add('streak_7');
  if (state.redeemed.length >= 1) add('redeem_first');
  if ((state.classCounts?.Plastic || 0) >= 5) add('plastic_5');

  const prev = state.badges.length;
  state.badges = Array.from(unlocked);
  return state.badges.length > prev ? state.badges.filter((b) => !new Set(state.badges.slice(0, prev)).has(b)) : [];
}

export function handleClassificationReward(currentUser, predictionResult) {
  const state = getRewardsState(currentUser);
  const cls = predictionResult?.predicted_class || 'Unknown';
  const conf = predictionResult?.confidence ?? 0;

  let base = CLASS_POINTS[cls] ?? 10;
  let bonus = 0;
  let reasons = [];

  // High confidence bonus
  if (conf >= 0.95) {
    bonus += 5;
    reasons.push('bonus akurasi tinggi');
  } else if (conf >= 0.85) {
    bonus += 2;
  }

  const amount = base + bonus;

  // Streak handling
  const today = todayStr();
  if (state.lastScanDate !== today) {
    const yesterday = new Date(Date.now() - 86400000).toISOString().slice(0, 10);
    if (state.lastScanDate === yesterday) {
      state.streak = (state.streak || 0) + 1;
    } else if (!state.lastScanDate) {
      state.streak = 1;
    } else {
      // gap >1 day -> reset but keep 1 today
      const diffDays = Math.floor((new Date(today) - new Date(state.lastScanDate)) / 86400000);
      state.streak = diffDays === 1 ? state.streak + 1 : 1;
    }
    state.lastScanDate = today;
    // streak bonus
    if (state.streak >= 3) {
      const streakBonus = Math.min(5 + state.streak, 15);
      // will add as separate entry via caller? keep combined for simplicity
      // add extra points for streak milestones
      if (state.streak === 3 || state.streak === 7) {
        // bonus entry
        state.points += streakBonus;
        state.totalEarned += streakBonus;
        addHistoryEntry(state, streakBonus, `Bonus streak ${state.streak} hari`, { type: 'streak' });
      }
    }
  }

  state.points += amount;
  state.totalEarned += amount;
  state.totalScans += 1;
  state.classCounts[cls] = (state.classCounts[cls] || 0) + 1;

  addHistoryEntry(state, amount, `Klasifikasi ${cls}${bonus ? ` (+${bonus} bonus)` : ''}`, {
    type: 'scan',
    className: cls,
    confidence: conf,
  });

  if (conf >= 0.95 && !state.badges.includes('high_conf')) {
    // will be auto via check
  }

  const prevLevel = getLevelInfo(state.points - amount).level;
  checkBadges(state);
  saveRewardsState(currentUser, state);

  const newLevel = getLevelInfo(state.points).level;
  const leveledUp = newLevel > prevLevel;

  return { amount, state, leveledUp, newLevelInfo: getLevelInfo(state.points) };
}

export function claimDailyReward(currentUser) {
  const state = getRewardsState(currentUser);
  const today = todayStr();
  if (state.lastDailyClaim === today) {
    return { success: false, message: 'Bonus harian sudah diklaim hari ini.', state };
  }
  const amount = 10 + Math.min((state.streak || 0) * 2, 20);
  state.points += amount;
  state.totalEarned += amount;
  state.lastDailyClaim = today;
  addHistoryEntry(state, amount, 'Bonus harian', { type: 'daily' });
  checkBadges(state);
  saveRewardsState(currentUser, state);
  return { success: true, amount, state };
}

export function redeemReward(currentUser, rewardId) {
  const state = getRewardsState(currentUser);
  const reward = REWARDS_CATALOG.find((r) => r.id === rewardId);
  if (!reward) return { success: false, message: 'Hadiah tidak ditemukan.' };
  if (state.points < reward.cost) {
    return { success: false, message: `Poin tidak cukup. Butuh ${reward.cost} poin.` };
  }
  state.points -= reward.cost;
  state.redeemed.unshift({
    id: Date.now(),
    rewardId: reward.id,
    title: reward.title,
    cost: reward.cost,
    date: new Date().toLocaleString('id-ID'),
    isoDate: new Date().toISOString(),
    code: `WASTE-${Math.random().toString(36).slice(2, 8).toUpperCase()}`,
  });
  addHistoryEntry(state, -reward.cost, `Tukar: ${reward.title}`, { type: 'redeem', rewardId });
  checkBadges(state);
  saveRewardsState(currentUser, state);
  return { success: true, reward, state };
}

export function canClaimDaily(currentUser) {
  const state = getRewardsState(currentUser);
  return state.lastDailyClaim !== todayStr();
}

// Mapper backend -> state frontend (agar UI sama)
export function mapBackendToState(backendData) {
  if (!backendData?.profile) return null;
  const p = backendData.profile;
  return {
    points: p.points ?? 0,
    totalEarned: p.total_earned ?? 0,
    totalScans: p.total_scans ?? 0,
    classCounts: p.class_counts ?? {},
    streak: p.streak ?? 0,
    lastScanDate: p.last_scan_date ?? null,
    lastDailyClaim: p.last_daily_claim ?? null,
    history: (backendData.point_history || []).map((h) => ({
      id: h.id,
      date: h.created_at,
      isoDate: h.created_at,
      amount: h.amount,
      reason: h.reason,
      type: h.type,
      meta_json: h.meta_json,
    })),
    redeemed: (backendData.redemptions || []).map((r) => ({
      id: r.id,
      rewardId: r.reward_id,
      title: r.title,
      cost: r.cost,
      date: r.created_at,
      isoDate: r.created_at,
      code: r.code,
    })),
    badges: p.badges || [],
    // tambahan backend
    _backend: true,
    canClaimDaily: backendData.can_claim_daily,
    catalog: backendData.catalog,
    badges_detail: backendData.badges_detail,
    levelBackend: p.level,
  };
}
