import React from 'react';

export default function PredictionHistory({ history, onClearHistory, onRefresh, isLoading, currentUser, onOpenAuth }) {
  const items = history?.items || [];

  return (
    <div className="bg-forest-card/90 border border-forest-border rounded-2xl p-6 sm:p-8 backdrop-blur-xl shadow-2xl space-y-6">
      {/* Header section */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-4 border-b border-forest-border">
        <div>
          <div className="flex items-center space-x-2">
            <h3 className="text-xl sm:text-2xl font-bold text-white tracking-tight">
              {currentUser ? 'Riwayat Klasifikasi Saya' : 'Riwayat Klasifikasi'}
            </h3>
            {currentUser && (
              <span className="px-2 py-0.5 rounded-full text-[11px] font-semibold bg-eco-900/70 text-eco-300 border border-eco-700/40">
                Akun Terverifikasi
              </span>
            )}
          </div>
          <p className="text-slate-400 text-xs sm:text-sm mt-0.5">
            {currentUser 
              ? `Tersimpan khusus untuk akun @${currentUser.username} (${currentUser.full_name || currentUser.email}).`
              : 'Menampilkan riwayat klasifikasi sampah.'}
          </p>
        </div>

        <div className="flex items-center space-x-2">
          <button
            type="button"
            onClick={onRefresh}
            disabled={isLoading}
            className="px-3 py-1.5 rounded-lg text-xs font-medium bg-slate-800 hover:bg-slate-700 text-slate-300 hover:text-white border border-forest-border transition-colors flex items-center space-x-1.5 disabled:opacity-50"
          >
            <svg className={`w-3.5 h-3.5 ${isLoading ? 'animate-spin' : ''}`} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/>
            </svg>
            <span>Segarkan</span>
          </button>

          {items.length > 0 && (
            <button
              type="button"
              onClick={onClearHistory}
              className="px-3 py-1.5 rounded-lg text-xs font-medium bg-red-950/50 hover:bg-red-900/60 text-red-300 border border-red-800/40 transition-colors flex items-center space-x-1.5"
            >
              <svg className="w-3.5 h-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <polyline points="3 6 5 6 21 6"></polyline>
                <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
              </svg>
              <span>Hapus Riwayat</span>
            </button>
          )}
        </div>
      </div>

      {/* Guest Login Suggestion Banner */}
      {!currentUser && (
        <div className="p-3.5 rounded-xl bg-forest-dark/80 border border-eco-800/40 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 text-xs text-slate-300">
          <div className="flex items-center space-x-2">
            <span className="text-base">💡</span>
            <span>
              Ingin riwayat klasifikasi Anda tersimpan permanen per akun? 
              <strong className="text-eco-300 ml-1">Masuk atau Daftar gratis.</strong>
            </span>
          </div>
          <button
            onClick={onOpenAuth}
            className="px-3 py-1 rounded-lg bg-eco-600 hover:bg-eco-500 text-white font-medium shadow-sm transition-colors text-xs whitespace-nowrap"
          >
            Masuk / Daftar
          </button>
        </div>
      )}

      {/* Table Content */}
      {items.length === 0 ? (
        <div className="py-12 text-center text-slate-400">
          <div className="w-12 h-12 rounded-xl bg-forest-dark border border-forest-border flex items-center justify-center mx-auto mb-3 text-slate-500 text-xl">
            📋
          </div>
          <p className="text-sm font-medium">Belum ada riwayat klasifikasi.</p>
          <p className="text-xs text-slate-500 mt-1">
            Foto yang Anda klasifikasikan akan otomatis tersimpan di sini.
          </p>
        </div>
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs sm:text-sm">
            <thead className="text-[11px] font-mono uppercase tracking-wider text-slate-400 bg-forest-dark/60 border-b border-forest-border">
              <tr>
                <th className="py-3 px-3">No</th>
                <th className="py-3 px-3">Nama File</th>
                <th className="py-3 px-3">Kelas Sampah</th>
                <th className="py-3 px-3">Confidence</th>
                <th className="py-3 px-3">Waktu</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-forest-border/40 font-mono">
              {items.map((item, index) => (
                <tr key={item.id} className="hover:bg-forest-dark/40 transition-colors">
                  <td className="py-3 px-3 text-slate-500">#{index + 1}</td>
                  <td className="py-3 px-3 text-slate-200 truncate max-w-[160px] sm:max-w-xs" title={item.filename}>
                    {item.filename}
                  </td>
                  <td className="py-3 px-3">
                    <span className="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-eco-900/60 text-eco-300 border border-eco-700/40">
                      {item.predicted_class}
                    </span>
                  </td>
                  <td className="py-3 px-3 text-eco-400 font-bold">
                    {item.confidence_percentage}
                  </td>
                  <td className="py-3 px-3 text-slate-400 text-xs">
                    {item.created_at}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
