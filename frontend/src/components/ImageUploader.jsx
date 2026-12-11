import React, { useState, useRef } from 'react';

// Preset sampel cepat untuk kemudahan demo pengujian langsung (Sesuai 12 Kelas Dataset Baru)
const SAMPLE_PRESETS = [
  {
    name: 'plastic',
    label: 'Botol Plastik',
    icon: '🟡',
    color: '#f59e0b',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="80" y="20" width="40" height="20" rx="6" fill="#0284c7"/><path d="M70 40H130L145 75V170C145 178 139 184 131 184H69C61 184 55 178 55 170V75L70 40Z" fill="#38bdf8" fill-opacity="0.75" stroke="#0284c7" stroke-width="6"/><line x1="65" y1="95" x2="135" y2="95" stroke="#0284c7" stroke-width="4" stroke-dasharray="6 6"/><line x1="65" y1="125" x2="135" y2="125" stroke="#0284c7" stroke-width="4" stroke-dasharray="6 6"/></svg>`
  },
  {
    name: 'biological',
    label: 'Organik / Sisa Makanan',
    icon: '🍏',
    color: '#10b981',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><path d="M60 135C75 150 125 150 145 130C155 120 155 90 135 70C115 50 90 55 70 75C50 95 45 120 60 135Z" fill="#10b981" fill-opacity="0.85" stroke="#047857" stroke-width="6"/><path d="M70 75C85 85 105 90 125 85" stroke="#047857" stroke-width="5" stroke-linecap="round"/><path d="M105 50C110 40 125 35 135 40" stroke="#059669" stroke-width="6" stroke-linecap="round"/></svg>`
  },
  {
    name: 'cardboard',
    label: 'Kardus Karton',
    icon: '📦',
    color: '#d97706',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><path d="M100 35L45 62L100 90L155 62L100 35Z" fill="#d97706" stroke="#92400e" stroke-width="5"/><path d="M45 62V138L100 165V90L45 62Z" fill="#b45309" stroke="#92400e" stroke-width="5"/><path d="M155 62V138L100 165V90L155 62Z" fill="#78350f" stroke="#92400e" stroke-width="5"/></svg>`
  },
  {
    name: 'metal',
    label: 'Kaleng Logam',
    icon: '🥫',
    color: '#64748b',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="65" y="50" width="70" height="110" rx="10" fill="#94a3b8" stroke="#cbd5e1" stroke-width="6"/><ellipse cx="100" cy="50" rx="35" ry="12" fill="#cbd5e1" stroke="#cbd5e1" stroke-width="4"/><ellipse cx="100" cy="160" rx="35" ry="12" fill="#64748b" stroke="#cbd5e1" stroke-width="4"/><circle cx="100" cy="70" r="6" fill="#334155"/></svg>`
  },
  {
    name: 'battery',
    label: 'Baterai & B3',
    icon: '🔋',
    color: '#ef4444',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="85" y="30" width="30" height="15" rx="3" fill="#cbd5e1"/><rect x="65" y="45" width="70" height="120" rx="10" fill="#ef4444" stroke="#dc2626" stroke-width="5"/><rect x="65" y="45" width="70" height="35" fill="#f87171"/><path d="M100 95L90 120H110L100 145" stroke="#ffffff" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>`
  },
  {
    name: 'clothes',
    label: 'Pakaian & Kain',
    icon: '👕',
    color: '#ec4899',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><path d="M70 45L40 75L60 95L75 80V160H125V80L140 95L160 75L130 45H100H70Z" fill="#ec4899" stroke="#be185d" stroke-width="6"/><path d="M85 45C85 60 115 60 115 45" stroke="#be185d" stroke-width="5"/></svg>`
  },
  {
    name: 'paper',
    label: 'Kertas HVS',
    icon: '📄',
    color: '#3b82f6',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="55" y="35" width="90" height="130" rx="6" fill="#60a5fa" fill-opacity="0.7" stroke="#2563eb" stroke-width="6"/><line x1="75" y1="65" x2="125" y2="65" stroke="#ffffff" stroke-width="6" stroke-linecap="round"/><line x1="75" y1="95" x2="125" y2="95" stroke="#ffffff" stroke-width="6" stroke-linecap="round"/><line x1="75" y1="125" x2="110" y2="125" stroke="#ffffff" stroke-width="6" stroke-linecap="round"/></svg>`
  },
  {
    name: 'shoes',
    label: 'Sepatu',
    icon: '👟',
    color: '#8b5cf6',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><path d="M45 130C60 130 90 120 110 100L135 110C155 120 165 140 160 155H40L45 130Z" fill="#8b5cf6" stroke="#6d28d9" stroke-width="6"/><rect x="40" y="150" width="120" height="15" rx="4" fill="#a78bfa"/></svg>`
  },
  {
    name: 'white-glass',
    label: 'Kaca Bening',
    icon: '🔷',
    color: '#06b6d4',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="85" y="25" width="30" height="35" fill="#22d3ee" fill-opacity="0.6" stroke="#0891b2" stroke-width="5"/><path d="M85 60L65 90V165C65 173 71 180 80 180H120C129 180 135 173 135 165V90L115 60H85Z" fill="#06b6d4" fill-opacity="0.5" stroke="#0891b2" stroke-width="6"/><path d="M78 100L95 150" stroke="#ffffff" stroke-width="5" stroke-linecap="round" stroke-opacity="0.6"/></svg>`
  },
  {
    name: 'brown-glass',
    label: 'Kaca Cokelat',
    icon: '🍾',
    color: '#78350f',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="85" y="25" width="30" height="35" fill="#92400e" stroke="#78350f" stroke-width="5"/><path d="M85 60L65 90V165C65 173 71 180 80 180H120C129 180 135 173 135 165V90L115 60H85Z" fill="#b45309" stroke="#78350f" stroke-width="6"/></svg>`
  },
  {
    name: 'green-glass',
    label: 'Kaca Hijau',
    icon: '🟢',
    color: '#059669',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="85" y="25" width="30" height="35" fill="#10b981" stroke="#059669" stroke-width="5"/><path d="M85 60L65 90V165C65 173 71 180 80 180H120C129 180 135 173 135 165V90L115 60H85Z" fill="#059669" stroke="#047857" stroke-width="6"/></svg>`
  },
  {
    name: 'trash',
    label: 'Residu / Campuran',
    icon: '🗑️',
    color: '#ef4444',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="65" y="50" width="70" height="110" rx="8" fill="#ef4444" stroke="#b91c1c" stroke-width="5"/><line x1="80" y1="70" x2="80" y2="140" stroke="#b91c1c" stroke-width="4"/><line x1="100" y1="70" x2="100" y2="140" stroke="#b91c1c" stroke-width="4"/><line x1="120" y1="70" x2="120" y2="140" stroke="#b91c1c" stroke-width="4"/></svg>`
  }
];

const SHORT = {
  plastic: 'Plastik',
  biological: 'Organik',
  cardboard: 'Kardus',
  metal: 'Logam',
  battery: 'Baterai',
  clothes: 'Tekstil',
  paper: 'Kertas',
  shoes: 'Sepatu',
  'white-glass': 'Kaca bening',
  'brown-glass': 'Kaca cokelat',
  'green-glass': 'Kaca hijau',
  trash: 'Residu',
};

const SWATCH = {
  plastic: '#C98A00',
  biological: '#2E7D4F',
  cardboard: '#B4701E',
  metal: '#5E6A66',
  battery: '#B93B25',
  clothes: '#A83E6B',
  paper: '#2F6FB0',
  shoes: '#6B4FA0',
  'white-glass': '#1F7F7D',
  'brown-glass': '#6B4423',
  'green-glass': '#3B7A3B',
  trash: '#4A4F4C',
};

export default function ImageUploader({ onClassify, isLoading }) {
  const [selectedFile, setSelectedFile] = useState(null);
  const [previewUrl, setPreviewUrl] = useState(null);
  const [isDragOver, setIsDragOver] = useState(false);
  const fileInputRef = useRef(null);

  const handleFileChange = (file) => {
    if (!file) return;

    const validTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/webp'];
    if (!validTypes.includes(file.type)) {
      alert('Harap pilih file gambar dengan format JPG, JPEG, PNG, atau WEBP.');
      return;
    }

    setSelectedFile(file);
    const objectUrl = URL.createObjectURL(file);
    setPreviewUrl(objectUrl);
  };

  const handleDrop = (e) => {
    e.preventDefault();
    setIsDragOver(false);
    if (e.dataTransfer.files && e.dataTransfer.files[0]) {
      handleFileChange(e.dataTransfer.files[0]);
    }
  };

  const handleDragOver = (e) => {
    e.preventDefault();
    setIsDragOver(true);
  };

  const handleDragLeave = () => {
    setIsDragOver(false);
  };

  const handleClear = () => {
    setSelectedFile(null);
    if (previewUrl) {
      URL.revokeObjectURL(previewUrl);
      setPreviewUrl(null);
    }
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
  };

  const handleSelectPreset = async (preset) => {
    const blob = new Blob([preset.svg], { type: 'image/svg+xml' });
    const file = new File([blob], `${preset.name.toLowerCase()}_sample.png`, { type: 'image/png' });
    handleFileChange(file);
  };

  const handleSubmit = () => {
    if (!selectedFile) return;
    onClassify(selectedFile);
  };

  const openPicker = () => {
    if (!previewUrl) fileInputRef.current?.click();
  };

  return (
    <section className="grid gap-6 lg:grid-cols-[0.92fr_1.08fr] lg:items-stretch lg:gap-8">
      {/* Statement */}
      <div className="flex flex-col justify-between">
        <div>
          <h1 className="text-display font-extrabold">
            Pilah sampah tanpa menebak.
          </h1>
          <p className="mt-5 max-w-md text-base leading-relaxed text-ink-soft">
            Foto satu barang. Model mengenali materialnya dari dua belas kategori, menunjukkan wadah yang benar, dan mencatat hasilnya ke riwayat.
          </p>
        </div>

        <ol className="mt-8 space-y-0 border-t-2 border-ink">
          {[
            { n: '1', t: 'Ambil foto barangnya', d: 'Pastikan objek terlihat jelas dan tidak tertutup.' },
            { n: '2', t: 'Model memilih satu kategori', d: 'Dari plastik, kertas, logam, kaca, hingga limbah B3.' },
            { n: '3', t: 'Buang ke wadah yang ditunjukkan', d: 'Setiap hasil menyertakan tips penanganan.' },
          ].map((step) => (
            <li key={step.n} className="flex gap-4 border-b-2 border-ink/15 py-3.5">
              <span className="grid h-7 w-7 shrink-0 place-items-center border-2 border-ink text-small font-extrabold tabular-nums">
                {step.n}
              </span>
              <div>
                <p className="text-sm font-bold">{step.t}</p>
                <p className="mt-0.5 text-small text-ink-soft">{step.d}</p>
              </div>
            </li>
          ))}
        </ol>
      </div>

      {/* Sorting tray */}
      <div className="border-2 border-ink bg-panel shadow-[8px_8px_0_0_#122A1C]">
        <div className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 border-b-2 border-ink px-4 py-2.5">
          <span className="text-sm font-extrabold">Baki pemindaian</span>
          <span className="text-micro font-semibold text-ink-soft">JPG, PNG, atau WEBP, maksimal 10 MB</span>
        </div>

        <div className="p-4">
          <input
            type="file"
            ref={fileInputRef}
            onChange={(e) => handleFileChange(e.target.files[0])}
            accept="image/jpeg,image/png,image/webp"
            className="hidden"
          />

          <div
            role={previewUrl ? undefined : 'button'}
            tabIndex={previewUrl ? undefined : 0}
            aria-label={previewUrl ? undefined : 'Pilih foto sampah'}
            onKeyDown={(e) => {
              if (!previewUrl && (e.key === 'Enter' || e.key === ' ')) {
                e.preventDefault();
                openPicker();
              }
            }}
            onDrop={handleDrop}
            onDragOver={handleDragOver}
            onDragLeave={handleDragLeave}
            onClick={openPicker}
            className={`relative flex min-h-[280px] flex-col items-center justify-center border-2 p-4 transition-colors sm:min-h-[320px] ${
              previewUrl
                ? 'border-ink bg-ink'
                : isDragOver
                ? 'border-ink bg-signal/25'
                : 'cursor-pointer border-dashed border-line bg-concrete/30 hover:border-ink'
            }`}
          >
            {previewUrl ? (
              <div className="relative flex w-full flex-col items-center">
                <div className="relative w-full overflow-hidden border-2 border-panel/30">
                  <img
                    src={previewUrl}
                    alt="Pratinjau foto sampah"
                    className="mx-auto max-h-[300px] w-full object-contain"
                  />
                  {isLoading && (
                    <div className="absolute inset-0 flex flex-col items-center justify-center bg-ink/60">
                      <span className="absolute left-0 right-0 h-[3px] animate-scanSweep bg-signal shadow-[0_0_18px_4px_rgba(123,192,67,0.65)]" />
                      <span className="relative border-2 border-panel px-3 py-1.5 text-small font-bold text-panel">
                        Menganalisis citra…
                      </span>
                    </div>
                  )}
                </div>
                <div className="mt-2.5 flex w-full items-center justify-between gap-3 text-micro font-semibold text-panel/80">
                  <span className="truncate">{selectedFile?.name}</span>
                  <span className="shrink-0 tabular-nums">{(selectedFile?.size / 1024).toFixed(1)} KB</span>
                </div>
              </div>
            ) : (
              <div className="max-w-xs text-center">
                <div className="mx-auto mb-4 grid h-14 w-14 place-items-center border-2 border-ink bg-panel">
                  <svg className="h-7 w-7" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="M3 7V5a2 2 0 0 1 2-2h2" />
                    <path d="M17 3h2a2 2 0 0 1 2 2v2" />
                    <path d="M21 17v2a2 2 0 0 1-2 2h-2" />
                    <path d="M7 21H5a2 2 0 0 1-2-2v-2" />
                    <circle cx="12" cy="12" r="3.2" />
                  </svg>
                </div>
                <p className="text-base font-extrabold">Letakkan foto sampah di sini</p>
                <p className="mt-1 text-small text-ink-soft">atau klik untuk memilih file dari perangkat.</p>
              </div>
            )}
          </div>

          <div className="mt-4 flex flex-col gap-2 sm:flex-row">
            <button
              type="button"
              disabled={!selectedFile || isLoading}
              onClick={handleSubmit}
              className={`flex-1 border-2 border-ink px-5 py-3 text-sm font-extrabold transition-colors ${
                !selectedFile || isLoading
                  ? 'cursor-not-allowed bg-concrete-2 text-ink-soft/70'
                  : 'bg-signal text-ink hover:bg-signal-deep active:translate-y-px'
              }`}
            >
              {isLoading ? 'Sedang mengklasifikasi…' : 'Klasifikasi sampah'}
            </button>

            {previewUrl && !isLoading && (
              <button
                type="button"
                onClick={handleClear}
                className="border-2 border-ink bg-panel px-5 py-3 text-sm font-bold transition-colors hover:bg-concrete-2"
              >
                Ganti gambar
              </button>
            )}
          </div>
        </div>

        {/* Sample tiles */}
        <div className="border-t-2 border-ink px-4 py-3.5">
          <div className="mb-2.5">
            <span className="text-micro font-bold text-ink-soft">Coba dengan contoh</span>
          </div>
          <div className="grid grid-cols-2 gap-1.5 sm:grid-cols-3">
            {SAMPLE_PRESETS.map((preset) => (
              <button
                key={preset.name}
                type="button"
                onClick={() => handleSelectPreset(preset)}
                title={`Pilih sampel ${preset.label}`}
                className="flex items-center gap-2 border-2 border-ink/15 bg-panel px-2 py-1.5 text-left transition-colors hover:border-ink hover:bg-signal/10"
              >
                <span
                  className="h-3 w-3 shrink-0 border border-ink/30"
                  style={{ backgroundColor: SWATCH[preset.name] || '#5E6A66' }}
                  aria-hidden="true"
                />
                <span className="truncate text-micro font-semibold">{SHORT[preset.name] || preset.name}</span>
              </button>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
