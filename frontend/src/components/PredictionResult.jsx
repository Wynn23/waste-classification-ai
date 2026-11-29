import React from 'react';

// Nama, warna material, dan warna teks kontras untuk 12 kategori
const THEME = {
  battery: { name: 'Baterai & Limbah B3', swatch: '#B93B25', on: '#FBFBF7' },
  biological: { name: 'Organik & Sisa Makanan', swatch: '#2E7D4F', on: '#FBFBF7' },
  'brown-glass': { name: 'Kaca Cokelat', swatch: '#6B4423', on: '#FBFBF7' },
  cardboard: { name: 'Kardus & Karton', swatch: '#B4701E', on: '#FBFBF7' },
  clothes: { name: 'Pakaian & Tekstil', swatch: '#A83E6B', on: '#FBFBF7' },
  'green-glass': { name: 'Kaca Hijau', swatch: '#3B7A3B', on: '#FBFBF7' },
  metal: { name: 'Kaleng & Logam', swatch: '#5E6A66', on: '#FBFBF7' },
  paper: { name: 'Kertas', swatch: '#2F6FB0', on: '#FBFBF7' },
  plastic: { name: 'Plastik', swatch: '#C98A00', on: '#17231E' },
  shoes: { name: 'Sepatu & Alas Kaki', swatch: '#6B4FA0', on: '#FBFBF7' },
  trash: { name: 'Residu & Campuran', swatch: '#4A4F4C', on: '#FBFBF7' },
  'white-glass': { name: 'Kaca Bening', swatch: '#1F7F7D', on: '#FBFBF7' },
  // Fallback kelas lama
  Organic: { name: 'Organik', swatch: '#2E7D4F', on: '#FBFBF7' },
  Plastic: { name: 'Plastik', swatch: '#C98A00', on: '#17231E' },
  Paper: { name: 'Kertas', swatch: '#2F6FB0', on: '#FBFBF7' },
  Cardboard: { name: 'Kardus', swatch: '#B4701E', on: '#FBFBF7' },
  Metal: { name: 'Logam', swatch: '#5E6A66', on: '#FBFBF7' },
  Glass: { name: 'Kaca', swatch: '#1F7F7D', on: '#FBFBF7' },
};

const FALLBACK = { name: 'Material', swatch: '#5E6A66', on: '#FBFBF7' };

export default function PredictionResult({ result }) {
  if (!result) return null;

  const { predicted_class, confidence, confidence_percentage, all_predictions, details, timestamp } = result;
  const theme = THEME[predicted_class] || FALLBACK;
  const confidenceNum = Math.round(confidence * 100);

  return (
    <article className="animate-resultIn border-2 border-ink bg-panel">
      {/* Header band, diwarnai sesuai material */}
      <header
        className="flex flex-col justify-between gap-4 border-b-2 border-ink p-5 sm:flex-row sm:items-start sm:p-6"
        style={{ backgroundColor: theme.swatch, color: theme.on }}
      >
        <div className="min-w-0">
          <h2 className="text-h2 font-extrabold">{theme.name}</h2>
          <p className="mt-1 text-small font-semibold opacity-90">
            Kelas model: {predicted_class}
          </p>
        </div>
        <div className="shrink-0 sm:text-right">
          <span className="block text-5xl font-extrabold leading-none tabular-nums">
            {confidence_percentage}
          </span>
          <span className="mt-1 block text-micro font-bold opacity-80">keyakinan model</span>
        </div>
      </header>

      <div className="space-y-5 p-5 sm:p-6">
        {/* Bin + impact */}
        <div className="flex flex-col gap-3 border-2 border-ink/15 p-3.5 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex items-center gap-3">
            <span
              className="h-8 w-8 shrink-0 border-2 border-ink"
              style={{ backgroundColor: details?.bin_color || theme.swatch }}
              aria-hidden="true"
            />
            <div>
              <p className="text-micro font-bold text-ink-soft">Buang ke wadah</p>
              <p className="text-sm font-extrabold leading-tight">
                {details?.bin_name || 'Wadah sesuai kategori material'}
              </p>
            </div>
          </div>
        </div>

        <div className="grid gap-3 sm:grid-cols-2">
          <div className="border-2 border-ink/15 p-3.5">
            <p className="text-micro font-bold text-ink-soft">Terurai alami dalam</p>
            <p className="mt-1 text-xl font-extrabold leading-tight">
              {details?.degradation_time || 'Bervariasi'}
            </p>
          </div>
          <div className="border-2 border-ink/15 p-3.5">
            <p className="text-micro font-bold text-ink-soft">Dampak jika dipilah</p>
            <p className="mt-1 text-sm font-bold leading-snug">
              {details?.carbon_impact || 'Mengurangi tumpukan sampah di TPA'}
            </p>
          </div>
        </div>

        {/* Tips, ditampilkan sebagai urutan langkah */}
        {details?.recycling_tips && (
          <div>
            <h3 className="text-sm font-extrabold">Langkah penanganan</h3>
            <ol className="mt-2 space-y-2">
              {details.recycling_tips.map((tip, idx) => (
                <li key={idx} className="flex gap-2.5 text-small">
                  <span className="grid h-5 w-5 shrink-0 place-items-center bg-signal text-micro font-extrabold tabular-nums text-ink">
                    {idx + 1}
                  </span>
                  <span className="text-ink">{tip}</span>
                </li>
              ))}
            </ol>
          </div>
        )}

        {/* Distribution */}
        {all_predictions && all_predictions.length > 0 && (
          <div className="border-t-2 border-ink/15 pt-4">
            <h3 className="text-sm font-extrabold">Peluang tiap kategori</h3>
            <div className="mt-3 space-y-2">
              {all_predictions.map((item) => {
                const isTop = item.class_name === predicted_class;
                const itemTheme = THEME[item.class_name] || FALLBACK;
                return (
                  <div key={item.class_name} className="flex items-center gap-3 text-small">
                    <span className={`w-24 shrink-0 truncate tabular-nums ${isTop ? 'font-extrabold' : 'text-ink-soft'}`}>
                      {item.class_name}
                    </span>
                    <span className="h-2.5 flex-1 overflow-hidden border border-ink/15 bg-concrete-2">
                      <span
                        className="block h-full"
                        style={{
                          width: `${Math.max(item.percentage, 1)}%`,
                          backgroundColor: isTop ? itemTheme.swatch : 'rgba(23,35,30,0.22)',
                        }}
                      />
                    </span>
                    <span className={`w-14 shrink-0 text-right tabular-nums ${isTop ? 'font-extrabold' : 'text-ink-soft'}`}>
                      {item.percentage}%
                    </span>
                  </div>
                );
              })}
            </div>
          </div>
        )}

        <div className="flex flex-wrap items-center justify-between gap-2 border-t-2 border-ink/15 pt-3 text-micro font-semibold text-ink-soft">
          <span>Skor keyakinan: {confidenceNum}%</span>
          {timestamp && <span className="tabular-nums">Waktu inferensi {timestamp}</span>}
        </div>
      </div>
    </article>
  );
}
