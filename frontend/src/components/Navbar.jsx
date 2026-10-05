import React from 'react';

export default function Navbar({ onNavClick, activeTab, currentUser, onOpenAuth, onLogout, rewardsState }) {
  return (
    <nav className="sticky top-0 z-50 backdrop-blur-md bg-forest-dark/90 border-b border-forest-border shadow-lg">
      <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between h-16">
          {/* Brand Logo */}
          <div 
            className="flex items-center space-x-3 cursor-pointer select-none group" 
            onClick={() => onNavClick('scanner')}
          >
            <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-eco-500 to-teal-400 flex items-center justify-center shadow-lg shadow-eco-500/25 group-hover:scale-105 transition-transform">
              <svg className="w-6 h-6 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round">
                <path d="M7 19H4.815a1.83 1.83 0 0 1-1.57-.881 1.785 1.785 0 0 1-.004-1.784L7.196 9.5"></path>
                <path d="M11 19h8.2a1.8 1.8 0 0 0 1.58-2.67l-3.9-6.73"></path>
                <path d="m14 8-1.5-2.6a1.8 1.8 0 0 0-3.1 0L7.5 8"></path>
                <path d="m20 12-2 3.5"></path>
                <path d="m4 12 2-3.5"></path>
                <path d="m14 19 2-3.5"></path>
              </svg>
            </div>
            <div>
              <span className="text-xl font-bold tracking-tight text-white">
                Waste<span className="text-eco-400">AI</span>
              </span>
            </div>
          </div>

          {/* Navigation & User Auth Controls */}
          <div className="flex items-center space-x-2 sm:space-x-3">
            {/* Nav Tabs */}
            <button
              onClick={() => onNavClick('scanner')}
              className={`px-3 py-1.5 rounded-lg text-xs sm:text-sm font-medium transition-colors ${
                activeTab === 'scanner'
                  ? 'bg-eco-600/30 text-eco-300 border border-eco-500/30 font-semibold'
                  : 'text-slate-300 hover:text-white hover:bg-forest-card'
              }`}
            >
              Klasifikasi
            </button>
            <button
              onClick={() => onNavClick('history')}
              className={`px-3 py-1.5 rounded-lg text-xs sm:text-sm font-medium transition-colors ${
                activeTab === 'history'
                  ? 'bg-eco-600/30 text-eco-300 border border-eco-500/30 font-semibold'
                  : 'text-slate-300 hover:text-white hover:bg-forest-card'
              }`}
            >
              Riwayat
            </button>
            <button
              onClick={() => onNavClick('classes')}
              className={`px-3 py-1.5 rounded-lg text-xs sm:text-sm font-medium transition-colors ${
                activeTab === 'classes'
                  ? 'bg-eco-600/30 text-eco-300 border border-eco-500/30 font-semibold'
                  : 'text-slate-300 hover:text-white hover:bg-forest-card'
              }`}
            >
              6 Kategori
            </button>
            <button
              onClick={() => onNavClick('rewards')}
              className={`px-3 py-1.5 rounded-lg text-xs sm:text-sm font-medium transition-colors relative ${
                activeTab === 'rewards'
                  ? 'bg-amber-600/25 text-amber-300 border border-amber-500/30 font-semibold'
                  : 'text-slate-300 hover:text-white hover:bg-forest-card'
              }`}
            >
              <span className="hidden sm:inline">🎁 Rewards</span>
              <span className="sm:hidden">🎁</span>
              {rewardsState && rewardsState.points > 0 && (
                <span className="absolute -top-1.5 -right-1.5 px-1 py-0.5 rounded-full bg-amber-500 text-black text-[10px] font-black leading-none min-w-[18px] text-center border border-amber-300">
                  {rewardsState.points > 999 ? '999+' : rewardsState.points}
                </span>
              )}
            </button>

            {/* Points Pill (desktop) */}
            {rewardsState && (
              <div className="hidden lg:flex items-center space-x-1 px-2.5 py-1 rounded-full bg-gradient-to-r from-amber-500/20 to-orange-500/20 border border-amber-600/30 text-amber-300 text-xs font-mono font-bold">
                <span>⭐</span>
                <span>{rewardsState.points.toLocaleString('id-ID')}</span>
                <span className="text-amber-400/60 font-normal">poin</span>
              </div>
            )}

            {/* User Auth Section */}
            <div className="pl-2 border-l border-forest-border flex items-center space-x-2">
              {currentUser ? (
                <div className="flex items-center space-x-2">
                  <div className="flex items-center space-x-1.5 px-2.5 py-1 rounded-lg bg-eco-950/60 border border-eco-700/40 text-eco-300 text-xs">
                    <span className="w-5 h-5 rounded-full bg-eco-500/20 text-eco-400 flex items-center justify-center font-bold text-[10px]">
                      {(currentUser.full_name || currentUser.username).charAt(0).toUpperCase()}
                    </span>
                    <span className="max-w-[100px] truncate font-medium">
                      {currentUser.full_name || currentUser.username}
                    </span>
                  </div>
                  <button
                    onClick={onLogout}
                    title="Keluar akun"
                    className="p-1.5 rounded-lg text-xs text-slate-400 hover:text-red-300 hover:bg-red-950/40 border border-transparent hover:border-red-800/40 transition-colors flex items-center space-x-1"
                  >
                    <svg className="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path>
                      <polyline points="16 17 21 12 16 7"></polyline>
                      <line x1="21" y1="12" x2="9" y2="12"></line>
                    </svg>
                    <span className="hidden sm:inline">Keluar</span>
                  </button>
                </div>
              ) : (
                <button
                  onClick={onOpenAuth}
                  className="px-3 py-1.5 rounded-lg text-xs sm:text-sm font-semibold bg-gradient-to-r from-eco-600 to-emerald-600 hover:from-eco-500 hover:to-emerald-500 text-white shadow-md shadow-eco-600/20 transition-all flex items-center space-x-1.5"
                >
                  <svg className="w-3.5 h-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"></path>
                    <circle cx="12" cy="7" r="4"></circle>
                  </svg>
                  <span>Masuk</span>
                </button>
              )}
            </div>
          </div>
        </div>
      </div>
    </nav>
  );
}
