import React from 'react';

// Pemetaan warna dan ikon kelas sampah
const CLASS_THEMES = {
  Organic: {
    badge: 'bg-emerald-500/20 text-emerald-300 border-emerald-500/40',
    bar: 'from-emerald-600 to-teal-400',
    icon: '🟢',
    bgLight: 'bg-emerald-950/30'
  },
  Plastic: {
    badge: 'bg-amber-500/20 text-amber-300 border-amber-500/40',
    bar: 'from-amber-500 to-yellow-400',
    icon: '🟡',
    bgLight: 'bg-amber-950/30'
  },
  Paper: {
    badge: 'bg-blue-500/20 text-blue-300 border-blue-500/40',
    bar: 'from-blue-600 to-sky-400',
    icon: '🔵',
    bgLight: 'bg-blue-950/30'
  },
  Cardboard: {
    badge: 'bg-orange-500/20 text-orange-300 border-orange-500/40',
    bar: 'from-orange-600 to-amber-500',
    icon: '📦',
    bgLight: 'bg-orange-950/30'
  },
  Metal: {
    badge: 'bg-slate-400/20 text-slate-300 border-slate-400/40',
    bar: 'from-slate-500 to-zinc-400',
    icon: '🥫',
    bgLight: 'bg-slate-900/40'
  },
  Glass: {
    badge: 'bg-cyan-500/20 text-cyan-300 border-cyan-500/40',
    bar: 'from-cyan-600 to-teal-400',
    icon: '🔷',
    bgLight: 'bg-cyan-950/30'
  }
};

export default function PredictionResult({ result }) {
  if (!result) return null;

  const { predicted_class, confidence, confidence_percentage, all_predictions, details, timestamp } = result;
  const theme = CLASS_THEMES[predicted_class] || {
    badge: 'bg-eco-500/20 text-eco-300 border-eco-500/40',
    bar: 'from-eco-600 to-teal-400',
    icon: '♻️',
    bgLight: 'bg-eco-950/30'
  };

  const confidenceNum = Math.round(confidence * 100);

  return (
    <div className="bg-forest-card/90 border border-forest-border rounded-2xl p-6 sm:p-8 backdrop-blur-xl shadow-2xl space-y-6">
      {/* Header Result */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-6 border-b border-forest-border">
        <div>
          <span className="text-xs font-mono uppercase tracking-wider text-slate-400">
            Hasil Klasifikasi AI
          </span>
          <div className="flex items-center space-x-3 mt-1">
            <span className="text-3xl">{details?.bin_icon || theme.icon}</span>
            <h3 className="text-2xl sm:text-3xl font-extrabold text-white tracking-tight">
              Sampah {predicted_class}
            </h3>
            <span className={`text-xs px-2.5 py-1 rounded-full font-semibold border ${theme.badge}`}>
              {predicted_class}
            </span>
          </div>
        </div>

        {/* Confidence Percentage Badge */}
        <div className="flex sm:flex-col items-baseline sm:items-end justify-between sm:justify-center">
          <span className="text-3xl sm:text-4xl font-black font-mono text-eco-400">
            {confidence_percentage}
          </span>
          <span className="text-xs text-slate-400 uppercase tracking-wider">
            Tingkat Keyakinan
          </span>
        </div>
      </div>

      {/* Confidence Progress Bar */}
      <div>
        <div className="flex justify-between text-xs font-mono text-slate-400 mb-1.5">
          <span>Confidence Score</span>
          <span className="text-eco-300 font-bold">{confidenceNum}%</span>
        </div>
        <div className="w-full h-3.5 bg-forest-dark rounded-full overflow-hidden p-0.5 border border-forest-border">
          <div
            className={`h-full rounded-full bg-gradient-to-r ${theme.bar} transition-all duration-700 ease-out`}
            style={{ width: `${confidenceNum}%` }}
          />
        </div>
      </div>

      {/* Recommended Bin & Environmental Impact Card */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {/* Recommended Bin */}
        <div className="p-4 rounded-xl border border-forest-border bg-forest-dark/60 flex items-start space-x-3.5">
          <div className="text-2xl p-2 rounded-lg bg-black/40">
            {details?.bin_icon || '🗑️'}
          </div>
          <div>
            <span className="text-xs uppercase text-slate-400 font-semibold tracking-wider">
              Wadah Tempat Sampah
            </span>
            <h4 className="text-sm font-bold text-white mt-0.5">
              {details?.bin_name || 'Tempat Sampah Sesuai Kategori'}
            </h4>
            <p className="text-xs text-slate-400 mt-1">
              Pilah sampah ke wadah ini agar mudah didaur ulang oleh petugas kebersihan.
            </p>
          </div>
        </div>

        {/* Carbon & Degradation Impact */}
        <div className="p-4 rounded-xl border border-forest-border bg-forest-dark/60 flex items-start space-x-3.5">
          <div className="text-2xl p-2 rounded-lg bg-black/40">
            🌱
          </div>
          <div>
            <span className="text-xs uppercase text-slate-400 font-semibold tracking-wider">
              Dampak Lingkungan
            </span>
            <div className="text-xs text-emerald-400 font-mono font-semibold mt-0.5">
              {details?.carbon_impact || 'Mengurangi akumulasi sampah TPA'}
            </div>
            <div className="text-xs text-slate-400 mt-1">
              Waktu terurai alami: <strong className="text-slate-200">{details?.degradation_time || 'Bervariasi'}</strong>
            </div>
          </div>
        </div>
      </div>

      {/* Actionable Recycling Guidelines */}
      {details?.recycling_tips && (
        <div className="p-4 rounded-xl border border-forest-border bg-forest-dark/40">
          <h4 className="text-xs font-semibold uppercase tracking-wider text-slate-300 mb-2 flex items-center space-x-2">
            <svg className="w-4 h-4 text-eco-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
            <span>Langkah Penanganan yang Dianjurkan:</span>
          </h4>
          <ul className="space-y-1.5">
            {details.recycling_tips.map((tip, idx) => (
              <li key={idx} className="text-xs sm:text-sm text-slate-300 flex items-start space-x-2">
                <span className="w-4 h-4 rounded-full bg-eco-900/80 text-eco-300 text-xs font-bold flex items-center justify-center flex-shrink-0 mt-0.5">
                  {idx + 1}
                </span>
                <span>{tip}</span>
              </li>
            ))}
          </ul>
        </div>
      )}

      {/* All Classes Probability Breakdown */}
      {all_predictions && all_predictions.length > 0 && (
        <div className="pt-4 border-t border-forest-border">
          <h4 className="text-xs font-semibold uppercase tracking-wider text-slate-400 mb-3">
            Distribusi Probabilitas Model (Semua Kelas):
          </h4>
          <div className="space-y-2.5">
            {all_predictions.map((item) => {
              const isTop = item.class_name === predicted_class;
              return (
                <div key={item.class_name} className="flex items-center space-x-3 text-xs sm:text-sm">
                  <span className={`w-24 font-mono font-medium truncate ${
                    isTop ? 'text-white font-bold' : 'text-slate-400'
                  }`}>
                    {item.class_name}
                  </span>
                  <div className="flex-1 h-2 bg-forest-dark rounded-full overflow-hidden border border-forest-border/60">
                    <div
                      className={`h-full rounded-full transition-all duration-500 ${
                        isTop ? 'bg-eco-400' : 'bg-slate-600'
                      }`}
                      style={{ width: `${Math.max(item.percentage, 1)}%` }}
                    />
                  </div>
                  <span className={`w-14 text-right font-mono ${
                    isTop ? 'text-eco-400 font-bold' : 'text-slate-500'
                  }`}>
                    {item.percentage}%
                  </span>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {timestamp && (
        <div className="text-right text-[11px] font-mono text-slate-500">
          Waktu inferensi: {timestamp}
        </div>
      )}
    </div>
  );
}
