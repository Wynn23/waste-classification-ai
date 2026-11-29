import React from 'react';

const SWATCH = {
  battery: '#B93B25',
  biological: '#2E7D4F',
  'brown-glass': '#6B4423',
  cardboard: '#B4701E',
  clothes: '#A83E6B',
  'green-glass': '#3B7A3B',
  metal: '#5E6A66',
  paper: '#2F6FB0',
  plastic: '#C98A00',
  shoes: '#6B4FA0',
  trash: '#4A4F4C',
  'white-glass': '#1F7F7D',
};

export default function PredictionHistory({ history, onClearHistory, onRefresh, isLoading, currentUser, onOpenAuth }) {
  const items = history?.items || [];

  return (
    <section className="border-2 border-ink bg-panel">
      {/* Header */}
      <div className="flex flex-col justify-between gap-4 border-b-2 border-ink p-5 sm:flex-row sm:items-end sm:p-6">
        <div>
          <h2 className="text-h2 font-extrabold">
            {currentUser ? 'Riwayat saya' : 'Riwayat klasifikasi'}
          </h2>
          <p className="mt-1.5 text-small text-ink-soft">
            {currentUser
              ? `Tersimpan untuk akun @${currentUser.username}.`
              : 'Menampilkan riwayat klasifikasi di perangkat ini.'}
          </p>
        </div>

        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={onRefresh}
            disabled={isLoading}
            className="flex items-center gap-1.5 border-2 border-ink bg-panel px-3 py-1.5 text-small font-bold transition-colors hover:bg-concrete-2 disabled:opacity-50"
          >
            <svg className={`h-3.5 w-3.5 ${isLoading ? 'animate-spin' : ''}`} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
              <path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8" />
              <path d="M3 3v5h5" />
            </svg>
            Segarkan
          </button>

          {items.length > 0 && (
            <button
              type="button"
              onClick={onClearHistory}
              className="flex items-center gap-1.5 border-2 border-brick px-3 py-1.5 text-small font-bold text-brick transition-colors hover:bg-brick hover:text-panel"
            >
              <svg className="h-3.5 w-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
                <polyline points="3 6 5 6 21 6" />
                <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
              </svg>
              Hapus
            </button>
          )}
        </div>
      </div>

      {/* Guest prompt */}
      {!currentUser && (
        <div className="flex flex-col items-start justify-between gap-3 border-b-2 border-ink bg-signal/25 px-5 py-3 sm:flex-row sm:items-center sm:px-6">
          <p className="text-small font-semibold">
            Masuk agar riwayat tersimpan permanen per akun.
          </p>
          <button
            type="button"
            onClick={onOpenAuth}
            className="shrink-0 border-2 border-ink bg-ink px-3 py-1 text-small font-bold text-panel transition-colors hover:bg-ink-soft focus-on-dark"
          >
            Masuk atau daftar
          </button>
        </div>
      )}

      {/* Content */}
      {items.length === 0 ? (
        <div className="px-6 py-14 text-center">
          <div className="mx-auto mb-3 grid h-12 w-12 place-items-center border-2 border-dashed border-line text-ink-soft">
            <svg className="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden="true">
              <path d="M4 4h16v16H4z" />
              <path d="M4 9h16" />
              <path d="M9 9v11" />
            </svg>
          </div>
          <p className="text-base font-extrabold">Belum ada yang dipindai.</p>
          <p className="mx-auto mt-1 max-w-sm text-small text-ink-soft">
            Mulai dari satu foto di tab Klasifikasi. Setiap hasil otomatis tercatat di sini.
          </p>
        </div>
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full text-left text-small">
            <thead className="bg-ink text-panel">
              <tr>
                <th className="px-3 py-2.5 text-micro font-bold">No</th>
                <th className="px-3 py-2.5 text-micro font-bold">Nama file</th>
                <th className="px-3 py-2.5 text-micro font-bold">Kategori</th>
                <th className="px-3 py-2.5 text-micro font-bold">Keyakinan</th>
                <th className="px-3 py-2.5 text-micro font-bold">Waktu</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-ink/15">
              {items.map((item, index) => (
                <tr key={item.id} className="transition-colors hover:bg-signal/10">
                  <td className="px-3 py-2.5 tabular-nums text-ink-soft">{index + 1}</td>
                  <td className="max-w-[180px] truncate px-3 py-2.5 font-semibold sm:max-w-xs" title={item.filename}>
                    {item.filename}
                  </td>
                  <td className="px-3 py-2.5">
                    <span className="inline-flex items-center gap-1.5 border-2 border-ink/15 px-1.5 py-0.5 text-micro font-bold">
                      <span
                        className="h-2 w-2"
                        style={{ backgroundColor: SWATCH[item.predicted_class] || '#5E6A66' }}
                        aria-hidden="true"
                      />
                      {item.predicted_class}
                    </span>
                  </td>
                  <td className="px-3 py-2.5 font-extrabold tabular-nums">{item.confidence_percentage}</td>
                  <td className="px-3 py-2.5 text-micro text-ink-soft">{item.created_at}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  );
}
