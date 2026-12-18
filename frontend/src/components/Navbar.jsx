import React from 'react';

const TABS = [
  { id: 'landing', label: 'Beranda' },
  { id: 'scanner', label: 'Klasifikasi' },
  { id: 'history', label: 'Riwayat' },
  { id: 'classes', label: 'Kategori' },
  { id: 'rewards', label: 'Poin' },
];

export default function Navbar({ onNavClick, activeTab, currentUser, onOpenAuth, onLogout, rewardsState }) {
  const points = rewardsState?.points || 0;

  return (
    <nav className="sticky top-0 z-50 border-b-2 border-ink bg-concrete/95 backdrop-blur-sm">
      <div className="mx-auto max-w-6xl px-4 sm:px-6 lg:px-8">
        <div className="flex h-16 items-center gap-3">
          {/* Brand */}
          <button
            type="button"
            onClick={() => onNavClick('landing')}
            className="flex shrink-0 items-center gap-2.5 focus-on-dark"
            aria-label="WasteAI, kembali ke beranda"
          >
            <span className="grid h-9 w-9 place-items-center border-2 border-ink bg-ink text-signal">
              <svg className="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                <path d="M7 19H4.815a1.83 1.83 0 0 1-1.57-.881 1.785 1.785 0 0 1-.004-1.784L7.196 9.5" />
                <path d="M11 19h8.2a1.8 1.8 0 0 0 1.58-2.67l-3.9-6.73" />
                <path d="m14 8-1.5-2.6a1.8 1.8 0 0 0-3.1 0L7.5 8" />
                <path d="m20 12-2 3.5" />
                <path d="m4 12 2-3.5" />
                <path d="m14 19 2-3.5" />
              </svg>
            </span>
            <span className="archivo-expanded text-lg font-extrabold tracking-tight">WASTEAI</span>
          </button>

          {/* Desktop tabs */}
          <div className="ml-2 hidden h-16 items-center md:flex">
            {TABS.map((tab) => {
              const active = activeTab === tab.id;
              return (
                <button
                  key={tab.id}
                  type="button"
                  onClick={() => onNavClick(tab.id)}
                  aria-current={active ? 'page' : undefined}
                  className={`flex h-16 items-center border-b-2 px-3 text-sm font-semibold transition-colors ${
                    active
                      ? 'border-ink text-ink'
                      : 'border-transparent text-ink-soft hover:text-ink'
                  }`}
                >
                  {tab.label}
                </button>
              );
            })}
          </div>

          <div className="ml-auto flex items-center gap-2">
            {/* Quick Download APK */}
            <a
              href={`${import.meta.env.BASE_URL}downloads/WasteAI.apk`}
              download="WasteAI-v1.0.0.apk"
              title="Download Aplikasi Android (APK)"
              className="hidden items-center gap-1.5 border-2 border-ink bg-panel px-2.5 py-1 text-small font-extrabold text-ink transition-colors hover:bg-signal sm:inline-flex"
            >
              <svg className="h-3.5 w-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
                <polyline points="7 10 12 15 17 10" />
                <line x1="12" y1="15" x2="12" y2="3" />
              </svg>
              <span>APK</span>
            </a>

            {/* Points pill */}
            <div className="hidden items-center gap-1.5 border-2 border-ink bg-signal px-2.5 py-1 sm:flex">
              <span className="h-2 w-2 bg-ink" aria-hidden="true" />
              <span className="text-sm font-extrabold tabular-nums">{points.toLocaleString('id-ID')}</span>
              <span className="text-micro font-semibold text-ink/70">poin</span>
            </div>

            {currentUser ? (
              <div className="flex items-center gap-1.5">
                <span className="flex items-center gap-1.5 border-2 border-ink bg-panel px-2 py-1">
                  <span className="grid h-5 w-5 place-items-center bg-ink text-micro font-extrabold text-panel">
                    {(currentUser.full_name || currentUser.username).charAt(0).toUpperCase()}
                  </span>
                  <span className="max-w-[90px] truncate text-small font-semibold">
                    {currentUser.full_name || currentUser.username}
                  </span>
                </span>
                <button
                  type="button"
                  onClick={onLogout}
                  title="Keluar akun"
                  className="flex items-center gap-1 border-2 border-transparent px-2 py-1.5 text-small font-semibold text-ink-soft transition-colors hover:border-ink hover:text-brick"
                >
                  <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
                    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                    <polyline points="16 17 21 12 16 7" />
                    <line x1="21" y1="12" x2="9" y2="12" />
                  </svg>
                  <span className="hidden sm:inline">Keluar</span>
                </button>
              </div>
            ) : (
              <button
                type="button"
                onClick={onOpenAuth}
                className="border-2 border-ink bg-ink px-3.5 py-1.5 text-small font-bold text-panel transition-colors hover:bg-ink-soft focus-on-dark"
              >
                Masuk
              </button>
            )}
          </div>
        </div>

        {/* Mobile tabs */}
        <div className="-mx-4 flex gap-1 overflow-x-auto px-4 pb-2 no-scrollbar md:hidden">
          {TABS.map((tab) => {
            const active = activeTab === tab.id;
            return (
              <button
                key={tab.id}
                type="button"
                onClick={() => onNavClick(tab.id)}
                aria-current={active ? 'page' : undefined}
                className={`relative shrink-0 border-2 px-3 py-1.5 text-small font-semibold transition-colors ${
                  active
                    ? 'border-ink bg-ink text-panel'
                    : 'border-ink/20 bg-panel text-ink-soft'
                }`}
              >
                {tab.label}
                {tab.id === 'rewards' && points > 0 && (
                  <span className="ml-1.5 inline-block bg-signal px-1 text-micro font-extrabold text-ink tabular-nums">
                    {points > 999 ? '999+' : points}
                  </span>
                )}
              </button>
            );
          })}
        </div>
      </div>
    </nav>
  );
}
