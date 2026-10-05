import React, { useState, useEffect } from 'react';
import {
  LEVELS,
  REWARDS_CATALOG,
  BADGES,
  getLevelInfo,
  claimDailyReward,
  redeemReward,
  canClaimDaily,
} from '../services/rewards';
import { claimDailyRewardApi, redeemRewardApi, getLeaderboardApi } from '../services/api';

export default function Rewards({ currentUser, rewardsState, onRefresh, showToast }) {
  const [subTab, setSubTab] = useState('catalog');
  const [redeemLoading, setRedeemLoading] = useState(null);
  const [leaderboard, setLeaderboard] = useState([]);
  const [lbLoading, setLbLoading] = useState(false);

  useEffect(() => {
    if (subTab === 'leaderboard') {
      setLbLoading(true);
      getLeaderboardApi(10)
        .then(setLeaderboard)
        .catch(() => setLeaderboard([]))
        .finally(() => setLbLoading(false));
    }
  }, [subTab]);

  if (!rewardsState) return null;

  const isBackend = !!rewardsState._backend;
  const levelInfo = getLevelInfo(rewardsState.points);
  const canClaim = isBackend
    ? rewardsState.canClaimDaily !== false
    : canClaimDaily(currentUser);

  const handleDailyClaim = async () => {
    if (currentUser) {
      try {
        const res = await claimDailyRewardApi();
        showToast?.(res.message || `Bonus harian diklaim! 🔥`);
        onRefresh?.();
      } catch (e) {
        showToast?.(e.message || 'Gagal klaim bonus.');
      }
    } else {
      const res = claimDailyReward(currentUser);
      if (res.success) {
        showToast?.(`Bonus harian +${res.amount} poin berhasil diklaim! 🔥`);
        onRefresh?.();
      } else {
        showToast?.(res.message);
      }
    }
  };

  const handleRedeem = async (rewardId) => {
    setRedeemLoading(rewardId);
    if (currentUser) {
      try {
        const res = await redeemRewardApi(rewardId);
        showToast?.(res.message || `Berhasil tukar hadiah 🎁`);
        onRefresh?.();
      } catch (e) {
        showToast?.(e.message || 'Gagal menukar hadiah.');
      } finally {
        setRedeemLoading(null);
      }
    } else {
      const res = redeemReward(currentUser, rewardId);
      setTimeout(() => setRedeemLoading(null), 300);
      if (res.success) {
        showToast?.(`Berhasil tukar: ${res.reward.title} — kode: ${res.state.redeemed[0].code} 🎁`);
        onRefresh?.();
      } else {
        showToast?.(res.message);
      }
    }
  };

  const unlockedSet = new Set(rewardsState.badges || []);

  return (
    <div className="space-y-6">
      {/* Guest banner */}
      {!currentUser && (
        <div className="p-3.5 rounded-xl bg-amber-950/30 border border-amber-700/40 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 text-xs text-amber-200/90">
          <div className="flex items-start space-x-2">
            <span className="text-base">⚠️</span>
            <span>
              Kamu dalam mode <strong>Tamu</strong> — poin tersimpan di perangkat ini saja.
              <strong className="text-amber-300 ml-1">Masuk agar poin permanen & tidak hilang (sync backend).</strong>
            </span>
          </div>
          <span className="text-[11px] font-mono px-2 py-1 rounded-full bg-amber-900/40 border border-amber-700/30">guest mode</span>
        </div>
      )}
      {currentUser && isBackend && (
        <div className="p-2.5 rounded-xl bg-emerald-950/30 border border-emerald-700/30 text-xs text-emerald-200 flex items-center gap-2">
          <span>✅</span> Poin tersimpan permanen di backend (lintas device). <span className="font-mono text-emerald-400/70">user_id: {currentUser.id}</span>
        </div>
      )}

      {/* Top Stats Hero */}
      <div className="bg-forest-card/90 border border-forest-border rounded-2xl p-6 sm:p-8 backdrop-blur-xl shadow-2xl overflow-hidden relative">
        <div className="absolute -top-10 -right-10 w-48 h-48 bg-eco-600/10 rounded-full blur-3xl pointer-events-none" />
        <div className="grid grid-cols-1 lg:grid-cols-[1.4fr_0.9fr] gap-6 relative">
          {/* Points & Level */}
          <div>
            <span className="text-[11px] font-mono uppercase tracking-[0.15em] text-eco-400">Eco Points</span>
            <div className="flex items-end gap-3 mt-1 flex-wrap">
              <span className="text-4xl sm:text-5xl font-black font-mono text-white tracking-tight">
                {rewardsState.points.toLocaleString('id-ID')}
              </span>
              <span className="text-sm text-slate-400 mb-1.5 font-mono">poin</span>
              <span className="ml-2 px-2.5 py-1 rounded-full text-xs font-bold border bg-eco-950/60 border-eco-700/40 text-eco-300 flex items-center gap-1.5">
                <span>{levelInfo.icon}</span> Lv.{levelInfo.level} · {levelInfo.title}
              </span>
            </div>

            {/* Level progress */}
            <div className="mt-4">
              <div className="flex justify-between text-[11px] font-mono text-slate-400 mb-1.5">
                <span>Level {levelInfo.level}</span>
                <span>
                  {levelInfo.next ? `${levelInfo.nextNeed} poin lagi ke Lv.${levelInfo.next.level}` : 'Level Maks!'}
                </span>
              </div>
              <div className="w-full h-2.5 bg-forest-dark rounded-full overflow-hidden border border-forest-border p-0.5">
                <div
                  className="h-full rounded-full bg-gradient-to-r from-eco-600 to-teal-400 transition-all duration-700"
                  style={{ width: `${levelInfo.progress}%` }}
                />
              </div>
              <div className="flex gap-1.5 mt-3 flex-wrap">
                {LEVELS.map((l) => (
                  <span
                    key={l.level}
                    className={`text-[10px] px-2 py-0.5 rounded-full border font-mono ${
                      l.level === levelInfo.level
                        ? 'bg-eco-600 text-white border-eco-500'
                        : l.level < levelInfo.level
                        ? 'bg-eco-900/40 text-eco-400 border-eco-700/30'
                        : 'bg-forest-dark text-slate-500 border-forest-border'
                    }`}
                  >
                    Lv.{l.level}
                  </span>
                ))}
              </div>
            </div>

            {/* Quick stats */}
            <div className="grid grid-cols-3 gap-3 mt-5">
              <div className="p-3 rounded-xl bg-forest-dark/60 border border-forest-border text-center">
                <div className="text-lg font-black text-white font-mono">{rewardsState.totalScans}</div>
                <div className="text-[11px] text-slate-400 uppercase tracking-wider">Total Scan</div>
              </div>
              <div className="p-3 rounded-xl bg-forest-dark/60 border border-forest-border text-center">
                <div className="text-lg font-black text-amber-300 font-mono">{rewardsState.totalEarned.toLocaleString('id-ID')}</div>
                <div className="text-[11px] text-slate-400 uppercase tracking-wider">Poin Earned</div>
              </div>
              <div className="p-3 rounded-xl bg-forest-dark/60 border border-forest-border text-center">
                <div className="text-lg font-black text-orange-300 font-mono flex items-center justify-center gap-1">
                  🔥 {rewardsState.streak || 0}
                </div>
                <div className="text-[11px] text-slate-400 uppercase tracking-wider">Streak Hari</div>
              </div>
            </div>
          </div>

          {/* Daily & How to earn */}
          <div className="space-y-4">
            <div className="p-4 rounded-xl border border-amber-700/30 bg-gradient-to-br from-amber-950/40 to-orange-950/30">
              <div className="flex items-center justify-between">
                <h4 className="text-sm font-bold text-amber-200 flex items-center gap-2">
                  <span>🎁</span> Bonus Harian
                </h4>
                <span className="text-[11px] px-2 py-0.5 rounded-full bg-amber-900/50 text-amber-300 border border-amber-700/30 font-mono">
                  +10 + streak bonus
                </span>
              </div>
              <p className="text-xs text-amber-200/70 mt-1">Klaim tiap hari untuk poin ekstra. Streak makin besar, bonus makin gede! {currentUser ? '(tersimpan di server)' : '(lokal)'}</p>
              <button
                onClick={handleDailyClaim}
                disabled={!canClaim}
                className={`w-full mt-3 py-2.5 rounded-xl text-sm font-bold transition-all flex items-center justify-center gap-2 ${
                  canClaim
                    ? 'bg-gradient-to-r from-amber-500 to-orange-500 hover:from-amber-400 hover:to-orange-400 text-white shadow-lg shadow-amber-600/20'
                    : 'bg-slate-800 text-slate-500 border border-slate-700 cursor-not-allowed'
                }`}
              >
                {canClaim ? 'Klaim Bonus Hari Ini' : 'Sudah Diklaim Hari Ini ✓'}
              </button>
              {!canClaim && <p className="text-[11px] text-slate-500 text-center mt-1.5">Kembali lagi besok</p>}
            </div>

            <div className="p-4 rounded-xl border border-forest-border bg-forest-dark/50">
              <h4 className="text-xs font-bold uppercase tracking-wider text-slate-300">Cara Dapat Poin</h4>
              <ul className="mt-2 space-y-1.5 text-xs text-slate-400">
                <li className="flex justify-between"><span>🧴 Plastik / 🥫 Metal / 🔷 Kaca</span><span className="font-mono text-eco-300">+14–15</span></li>
                <li className="flex justify-between"><span>📦 Kardus / 🔵 Kertas</span><span className="font-mono text-eco-300">+12</span></li>
                <li className="flex justify-between"><span>🟢 Organik</span><span className="font-mono text-eco-300">+10</span></li>
                <li className="flex justify-between"><span>🗑️ Residu</span><span className="font-mono text-slate-400">+8</span></li>
                <li className="flex justify-between"><span>💎 Akurasi ≥95%</span><span className="font-mono text-amber-300">+5 bonus</span></li>
                <li className="flex justify-between"><span>🔥 Streak 3/7 hari</span><span className="font-mono text-orange-300">+8–15</span></li>
              </ul>
            </div>
          </div>
        </div>
      </div>

      {/* Badges */}
      <div className="bg-forest-card/90 border border-forest-border rounded-2xl p-6 sm:p-8 backdrop-blur-xl shadow-2xl">
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-base font-bold text-white flex items-center gap-2">🏅 Lencana Pencapaian <span className="text-xs font-mono text-slate-400">({unlockedSet.size}/{BADGES.length})</span></h3>
        </div>
        <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3">
          {BADGES.map((b) => {
            const unlocked = unlockedSet.has(b.id);
            return (
              <div
                key={b.id}
                className={`p-3 rounded-xl border text-center transition-all ${
                  unlocked
                    ? 'bg-eco-950/40 border-eco-700/40 shadow-md'
                    : 'bg-forest-dark/40 border-forest-border opacity-60 grayscale'
                }`}
              >
                <div className="text-2xl">{b.icon}</div>
                <div className={`text-xs font-bold mt-1 ${unlocked ? 'text-white' : 'text-slate-400'}`}>{b.title}</div>
                <div className="text-[11px] text-slate-500">{b.desc}</div>
                <div className={`mt-1.5 text-[10px] px-1.5 py-0.5 rounded-full inline-block font-mono ${unlocked ? 'bg-eco-600 text-white' : 'bg-slate-800 text-slate-500'}`}>
                  {unlocked ? 'Terbuka ✓' : 'Terkunci'}
                </div>
              </div>
            );
          })}
        </div>
      </div>

      {/* Sub-tabs */}
      <div className="bg-forest-card/90 border border-forest-border rounded-2xl backdrop-blur-xl shadow-2xl overflow-hidden">
        <div className="flex p-1.5 gap-1.5 bg-forest-dark/60 border-b border-forest-border overflow-x-auto">
          {[
            { id: 'catalog', label: 'Katalog Hadiah', icon: '🎁' },
            { id: 'redeemed', label: `Hadiah Saya (${rewardsState.redeemed.length})`, icon: '📦' },
            { id: 'history', label: 'Riwayat Poin', icon: '📜' },
            { id: 'leaderboard', label: 'Leaderboard', icon: '🏆' },
          ].map((t) => (
            <button
              key={t.id}
              onClick={() => setSubTab(t.id)}
              className={`flex-1 py-2 rounded-lg text-xs sm:text-sm font-semibold flex items-center justify-center gap-1.5 transition-colors whitespace-nowrap ${
                subTab === t.id ? 'bg-eco-600 text-white shadow' : 'text-slate-400 hover:text-white hover:bg-forest-card'
              }`}
            >
              <span>{t.icon}</span> <span className="hidden sm:inline">{t.label}</span><span className="sm:hidden">{t.label.split(' ')[0]}</span>
            </button>
          ))}
        </div>

        <div className="p-6">
          {subTab === 'catalog' && (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
              {REWARDS_CATALOG.map((r) => {
                const affordable = rewardsState.points >= r.cost;
                return (
                  <div key={r.id} className="p-4 rounded-xl border border-forest-border bg-forest-dark/50 flex flex-col">
                    <div className="flex items-start justify-between">
                      <span className="text-3xl">{r.icon}</span>
                      <span className="text-[11px] px-2 py-0.5 rounded-full bg-eco-900/40 text-eco-300 border border-eco-700/30">{r.tag}</span>
                    </div>
                    <h4 className="text-sm font-bold text-white mt-2">{r.title}</h4>
                    <p className="text-xs text-slate-400 mt-0.5 flex-1">{r.desc}</p>
                    <div className="flex items-center justify-between mt-3">
                      <span className="text-sm font-mono font-bold text-amber-300">{r.cost} poin</span>
                      <span className="text-[11px] text-slate-500">stok {r.stock}</span>
                    </div>
                    <button
                      onClick={() => handleRedeem(r.id)}
                      disabled={!affordable || redeemLoading === r.id}
                      className={`mt-3 w-full py-2 rounded-xl text-xs font-bold transition-all flex items-center justify-center gap-1.5 ${
                        affordable
                          ? 'bg-gradient-to-r from-eco-600 to-teal-500 hover:from-eco-500 hover:to-teal-400 text-white shadow'
                          : 'bg-slate-800 text-slate-500 border border-slate-700 cursor-not-allowed'
                      }`}
                    >
                      {redeemLoading === r.id ? 'Memproses...' : affordable ? 'Tukar Sekarang' : `Butuh ${r.cost - rewardsState.points} poin lagi`}
                    </button>
                    {!currentUser && affordable && <p className="text-[11px] text-amber-400/70 mt-1 text-center">Login agar hadiah permanen</p>}
                  </div>
                );
              })}
            </div>
          )}

          {subTab === 'redeemed' && (
            <div>
              {rewardsState.redeemed.length === 0 ? (
                <div className="py-10 text-center text-slate-500 text-sm">Belum ada hadiah yang ditukar. Kumpulkan poin & tukarkan!</div>
              ) : (
                <div className="space-y-3">
                  {rewardsState.redeemed.map((it) => (
                    <div key={it.id} className="p-4 rounded-xl border border-eco-700/30 bg-eco-950/20 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                      <div>
                        <div className="text-sm font-bold text-white">{it.title}</div>
                        <div className="text-xs text-slate-400">{it.date} · {it.cost} poin</div>
                        <div className="mt-1 font-mono text-xs px-2 py-1 rounded bg-black/40 border border-forest-border inline-block text-eco-300">{it.code}</div>
                      </div>
                      <span className="text-xs px-3 py-1.5 rounded-lg bg-eco-600 text-white font-semibold">Siap Ditukar</span>
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}

          {subTab === 'history' && (
            <div>
              {rewardsState.history.length === 0 ? (
                <div className="py-10 text-center text-slate-500 text-sm">Belum ada riwayat poin.</div>
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full text-left text-xs sm:text-sm">
                    <thead className="text-[11px] font-mono uppercase tracking-wider text-slate-400 border-b border-forest-border">
                      <tr>
                        <th className="py-2 px-2">Waktu</th>
                        <th className="py-2 px-2">Aktivitas</th>
                        <th className="py-2 px-2 text-right">Poin</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-forest-border/40 font-mono">
                      {rewardsState.history.slice(0, 50).map((h) => (
                        <tr key={h.id} className="hover:bg-forest-dark/30">
                          <td className="py-2.5 px-2 text-slate-400 text-xs whitespace-nowrap">{h.date}</td>
                          <td className="py-2.5 px-2 text-slate-200">{h.reason}</td>
                          <td className={`py-2.5 px-2 text-right font-bold ${h.amount >= 0 ? 'text-eco-400' : 'text-red-400'}`}>
                            {h.amount >= 0 ? `+${h.amount}` : h.amount}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}

          {subTab === 'leaderboard' && (
            <div>
              {lbLoading ? (
                <div className="py-8 text-center text-slate-400 text-sm">Memuat leaderboard...</div>
              ) : leaderboard.length === 0 ? (
                <div className="py-8 text-center text-slate-500 text-sm">Belum ada data leaderboard. Jadi yang pertama!</div>
              ) : (
                <div className="space-y-2">
                  {leaderboard.map((e, idx) => (
                    <div key={e.user_id} className={`p-3.5 rounded-xl border flex items-center justify-between ${idx === 0 ? 'bg-amber-950/30 border-amber-700/30' : idx === 1 ? 'bg-slate-800/50 border-slate-600/30' : idx === 2 ? 'bg-orange-950/20 border-orange-700/20' : 'bg-forest-dark/40 border-forest-border'}`}>
                      <div className="flex items-center gap-3">
                        <span className="w-7 h-7 rounded-full bg-forest-dark border border-forest-border flex items-center justify-center text-xs font-black text-slate-300">#{idx + 1}</span>
                        <div>
                          <div className="text-sm font-bold text-white flex items-center gap-1.5">{e.level_icon} {e.username} <span className="text-xs font-normal text-slate-400">({e.level_title})</span></div>
                          <div className="text-xs text-slate-400 font-mono">{e.total_scans} scan · {e.total_earned.toLocaleString('id-ID')} earned</div>
                        </div>
                      </div>
                      <span className="font-mono font-black text-amber-300">{e.points} poin</span>
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
