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
        showToast?.(res.message || 'Bonus harian diklaim.');
        onRefresh?.();
      } catch (e) {
        showToast?.(e.message || 'Gagal klaim bonus.');
      }
    } else {
      const res = claimDailyReward(currentUser);
      if (res.success) {
        showToast?.(`Bonus harian +${res.amount} poin berhasil diklaim.`);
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
        showToast?.(res.message || 'Hadiah berhasil ditukar.');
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
        showToast?.(`Berhasil tukar ${res.reward.title}. Kode: ${res.state.redeemed[0].code}`);
        onRefresh?.();
      } else {
        showToast?.(res.message);
      }
    }
  };

  const unlockedSet = new Set(rewardsState.badges || []);
  const progressBlocks = 10;
  const filledBlocks = Math.round((levelInfo.progress / 100) * progressBlocks);

  return (
    <div className="space-y-5">
      {/* Guest banner */}
      {!currentUser && (
        <div className="flex flex-col items-start justify-between gap-3 border-2 border-ink bg-signal/25 p-3.5 sm:flex-row sm:items-center">
          <p className="text-small font-semibold">
            Mode tamu: poin hanya tersimpan di perangkat ini. Masuk agar poin permanen dan tersinkron.
          </p>
          <span className="shrink-0 border-2 border-ink px-2 py-0.5 text-micro font-bold">mode tamu</span>
        </div>
      )}
      {currentUser && isBackend && (
        <div className="border-2 border-ink/20 bg-panel p-2.5 text-small font-semibold text-ink-soft">
          Poin tersimpan permanen di server dan tersinkron lintas perangkat.
        </div>
      )}

      {/* Member card */}
      <section className="border-2 border-ink bg-ink text-panel">
        <div className="grid gap-6 p-5 sm:p-6 lg:grid-cols-[1.35fr_1fr]">
          <div>
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="text-micro font-bold text-panel/60">Poin eco</span>
              <span className="flex items-center gap-1.5 border-2 border-panel/30 px-2 py-0.5 text-micro font-bold">
                Lv.{levelInfo.level} {levelInfo.title}
              </span>
            </div>

            <div className="mt-2 flex items-end gap-2">
              <span className="text-5xl font-extrabold leading-none tabular-nums text-signal sm:text-6xl">
                {rewardsState.points.toLocaleString('id-ID')}
              </span>
              <span className="mb-1 text-small font-semibold text-panel/60">poin</span>
            </div>

            <div className="mt-5">
              <div className="flex justify-between text-micro font-semibold text-panel/60">
                <span>Level {levelInfo.level}</span>
                <span>
                  {levelInfo.next ? `${levelInfo.nextNeed} poin lagi ke Lv.${levelInfo.next.level}` : 'Level maksimal'}
                </span>
              </div>
              <div className="mt-2 flex gap-1" aria-hidden="true">
                {Array.from({ length: progressBlocks }).map((_, i) => (
                  <span
                    key={i}
                    className={`h-2.5 flex-1 ${i < filledBlocks ? 'bg-signal' : 'bg-panel/15'}`}
                  />
                ))}
              </div>
              <div className="mt-3 flex flex-wrap gap-1.5">
                {LEVELS.map((l) => (
                  <span
                    key={l.level}
                    className={`px-2 py-0.5 text-micro font-bold ${
                      l.level === levelInfo.level
                        ? 'bg-signal text-ink'
                        : l.level < levelInfo.level
                        ? 'border border-panel/30 text-panel/80'
                        : 'border border-panel/15 text-panel/35'
                    }`}
                  >
                    Lv.{l.level}
                  </span>
                ))}
              </div>
            </div>

            <div className="mt-5 grid grid-cols-3 gap-2.5">
              {[
                { k: 'Total scan', v: rewardsState.totalScans },
                { k: 'Poin didapat', v: rewardsState.totalEarned.toLocaleString('id-ID') },
                { k: 'Streak hari', v: rewardsState.streak || 0 },
              ].map((s) => (
                <div key={s.k} className="border-2 border-panel/20 p-2.5">
                  <div className="text-lg font-extrabold leading-none tabular-nums">{s.v}</div>
                  <div className="mt-1 text-micro font-semibold text-panel/55">{s.k}</div>
                </div>
              ))}
            </div>
          </div>

          <div className="space-y-3">
            <div className="border-2 border-ink bg-signal p-4 text-ink">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-extrabold">Bonus harian</h3>
                <span className="border-2 border-ink px-1.5 py-0.5 text-micro font-bold">+10 dan streak</span>
              </div>
              <p className="mt-1 text-small font-medium">
                Klaim tiap hari. Semakin panjang streak, semakin besar bonusnya.
              </p>
              <button
                type="button"
                onClick={handleDailyClaim}
                disabled={!canClaim}
                className={`mt-3 w-full border-2 border-ink py-2.5 text-sm font-extrabold transition-colors ${
                  canClaim
                    ? 'bg-ink text-panel hover:bg-ink-soft focus-on-dark'
                    : 'cursor-not-allowed bg-signal-deep/40 text-ink/50'
                }`}
              >
                {canClaim ? 'Klaim bonus hari ini' : 'Sudah diklaim hari ini'}
              </button>
              {!canClaim && <p className="mt-1.5 text-micro font-semibold text-ink/60">Kembali lagi besok.</p>}
            </div>

            <div className="border-2 border-panel/20 p-4">
              <h3 className="text-micro font-bold text-panel/60">Cara mendapat poin</h3>
              <ul className="mt-2 space-y-1.5 text-small">
                {[
                  ['Plastik, logam, kaca', '+14–15'],
                  ['Kardus dan kertas', '+12'],
                  ['Organik', '+10'],
                  ['Residu', '+8'],
                  ['Akurasi 95% ke atas', '+5 bonus'],
                  ['Streak 3 atau 7 hari', '+8–15'],
                ].map(([label, val]) => (
                  <li key={label} className="flex justify-between gap-3">
                    <span className="text-panel/70">{label}</span>
                    <span className="shrink-0 font-bold tabular-nums text-signal">{val}</span>
                  </li>
                ))}
              </ul>
            </div>
          </div>
        </div>
      </section>

      {/* Badges */}
      <section className="border-2 border-ink bg-panel">
        <div className="flex items-baseline justify-between gap-3 border-b-2 border-ink px-5 py-3.5">
          <h2 className="text-base font-extrabold">Lencana pencapaian</h2>
          <span className="text-micro font-bold text-ink-soft tabular-nums">{unlockedSet.size} dari {BADGES.length}</span>
        </div>
        <div className="grid grid-cols-2 gap-2.5 p-5 sm:grid-cols-3 lg:grid-cols-5">
          {BADGES.map((b) => {
            const unlocked = unlockedSet.has(b.id);
            return (
              <div
                key={b.id}
                className={`border-2 p-3 text-center ${
                  unlocked ? 'border-ink bg-signal/15' : 'border-dashed border-line opacity-70'
                }`}
              >
                <div className={`text-2xl ${unlocked ? '' : 'grayscale'}`} aria-hidden="true">{b.icon}</div>
                <div className={`mt-1 text-small font-extrabold ${unlocked ? 'text-ink' : 'text-ink-soft'}`}>{b.title}</div>
                <div className="text-micro text-ink-soft">{b.desc}</div>
                <div className={`mt-1.5 inline-block px-1.5 py-0.5 text-micro font-bold ${unlocked ? 'bg-ink text-panel' : 'bg-concrete-2 text-ink-soft'}`}>
                  {unlocked ? 'Terbuka' : 'Terkunci'}
                </div>
              </div>
            );
          })}
        </div>
      </section>

      {/* Sub-tabs */}
      <section className="border-2 border-ink bg-panel">
        <div className="flex overflow-x-auto border-b-2 border-ink no-scrollbar">
          {[
            { id: 'catalog', label: 'Katalog hadiah' },
            { id: 'redeemed', label: `Hadiah saya (${rewardsState.redeemed.length})` },
            { id: 'history', label: 'Riwayat poin' },
            { id: 'leaderboard', label: 'Peringkat' },
          ].map((t) => (
            <button
              key={t.id}
              type="button"
              onClick={() => setSubTab(t.id)}
              aria-current={subTab === t.id ? 'page' : undefined}
              className={`shrink-0 border-b-2 px-4 py-3 text-small font-bold transition-colors ${
                subTab === t.id
                  ? 'border-ink bg-signal/15 text-ink'
                  : 'border-transparent text-ink-soft hover:text-ink'
              }`}
            >
              {t.label}
            </button>
          ))}
        </div>

        <div className="p-5">
          {subTab === 'catalog' && (
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">
              {REWARDS_CATALOG.map((r) => {
                const affordable = rewardsState.points >= r.cost;
                return (
                  <div key={r.id} className="flex flex-col border-2 border-ink/20 p-4">
                    <div className="flex items-start justify-between gap-2">
                      <span className="text-2xl" aria-hidden="true">{r.icon}</span>
                      <span className="border-2 border-ink/15 px-1.5 py-0.5 text-micro font-bold text-ink-soft">{r.tag}</span>
                    </div>
                    <h3 className="mt-2 text-sm font-extrabold">{r.title}</h3>
                    <p className="mt-0.5 flex-1 text-small text-ink-soft">{r.desc}</p>
                    <div className="mt-3 flex items-baseline justify-between gap-2">
                      <span className="text-base font-extrabold tabular-nums">{r.cost} poin</span>
                      <span className="text-micro text-ink-soft tabular-nums">stok {r.stock}</span>
                    </div>
                    <button
                      type="button"
                      onClick={() => handleRedeem(r.id)}
                      disabled={!affordable || redeemLoading === r.id}
                      className={`mt-3 w-full border-2 border-ink py-2 text-small font-extrabold transition-colors ${
                        affordable
                          ? 'bg-signal text-ink hover:bg-signal-deep'
                          : 'cursor-not-allowed bg-concrete-2 text-ink-soft/70'
                      }`}
                    >
                      {redeemLoading === r.id
                        ? 'Memproses…'
                        : affordable
                        ? 'Tukar sekarang'
                        : `Butuh ${r.cost - rewardsState.points} poin lagi`}
                    </button>
                    {!currentUser && affordable && (
                      <p className="mt-1.5 text-center text-micro font-semibold text-ink-soft">Masuk agar hadiah permanen.</p>
                    )}
                  </div>
                );
              })}
            </div>
          )}

          {subTab === 'redeemed' && (
            <div>
              {rewardsState.redeemed.length === 0 ? (
                <p className="py-10 text-center text-small text-ink-soft">
                  Belum ada hadiah ditukar. Kumpulkan poin, lalu tukarkan di katalog.
                </p>
              ) : (
                <div className="space-y-2.5">
                  {rewardsState.redeemed.map((it) => (
                    <div key={it.id} className="flex flex-col justify-between gap-3 border-2 border-ink/20 p-4 sm:flex-row sm:items-center">
                      <div>
                        <div className="text-sm font-extrabold">{it.title}</div>
                        <div className="text-small text-ink-soft">{it.date}, {it.cost} poin</div>
                        <div className="mt-1.5 inline-block border-2 border-ink bg-signal/20 px-2 py-0.5 text-small font-bold tabular-nums">
                          {it.code}
                        </div>
                      </div>
                      <span className="self-start border-2 border-ink bg-ink px-2.5 py-1 text-micro font-bold text-panel sm:self-center">
                        Siap ditukar
                      </span>
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}

          {subTab === 'history' && (
            <div>
              {rewardsState.history.length === 0 ? (
                <p className="py-10 text-center text-small text-ink-soft">Belum ada riwayat poin.</p>
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full text-left text-small">
                    <thead className="border-b-2 border-ink text-micro font-bold text-ink-soft">
                      <tr>
                        <th className="py-2 pr-3">Waktu</th>
                        <th className="py-2 pr-3">Aktivitas</th>
                        <th className="py-2 text-right">Poin</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-ink/15">
                      {rewardsState.history.slice(0, 50).map((h) => (
                        <tr key={h.id}>
                          <td className="whitespace-nowrap py-2.5 pr-3 text-micro text-ink-soft tabular-nums">{h.date}</td>
                          <td className="py-2.5 pr-3">{h.reason}</td>
                          <td className={`py-2.5 text-right font-extrabold tabular-nums ${h.amount >= 0 ? 'text-organic' : 'text-brick'}`}>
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
                <p className="py-8 text-center text-small text-ink-soft">Memuat peringkat…</p>
              ) : leaderboard.length === 0 ? (
                <p className="py-8 text-center text-small text-ink-soft">Belum ada data peringkat. Jadilah yang pertama.</p>
              ) : (
                <div className="space-y-2">
                  {leaderboard.map((e, idx) => (
                    <div
                      key={e.user_id}
                      className={`flex items-center justify-between gap-3 border-2 p-3 ${
                        idx === 0 ? 'border-ink bg-signal/20' : 'border-ink/15'
                      }`}
                    >
                      <div className="flex min-w-0 items-center gap-3">
                        <span className="grid h-8 w-8 shrink-0 place-items-center border-2 border-ink text-small font-extrabold tabular-nums">
                          {idx + 1}
                        </span>
                        <div className="min-w-0">
                          <div className="truncate text-sm font-extrabold">
                            {e.username}{' '}
                            <span className="text-micro font-semibold text-ink-soft">{e.level_title}</span>
                          </div>
                          <div className="text-micro text-ink-soft tabular-nums">
                            {e.total_scans} scan, {e.total_earned.toLocaleString('id-ID')} poin didapat
                          </div>
                        </div>
                      </div>
                      <span className="shrink-0 text-sm font-extrabold tabular-nums">{e.points} poin</span>
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      </section>
    </div>
  );
}
