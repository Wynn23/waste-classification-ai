import React, { useState, useRef } from 'react';

// Preset sampel cepat untuk kemudahan demo pengujian langsung
const SAMPLE_PRESETS = [
  {
    name: 'Plastic',
    label: 'Botol Plastik',
    icon: '🧴',
    color: '#f59e0b',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="80" y="20" width="40" height="20" rx="6" fill="#0284c7"/><path d="M70 40H130L145 75V170C145 178 139 184 131 184H69C61 184 55 178 55 170V75L70 40Z" fill="#38bdf8" fill-opacity="0.75" stroke="#0284c7" stroke-width="6"/><line x1="65" y1="95" x2="135" y2="95" stroke="#0284c7" stroke-width="4" stroke-dasharray="6 6"/><line x1="65" y1="125" x2="135" y2="125" stroke="#0284c7" stroke-width="4" stroke-dasharray="6 6"/></svg>`
  },
  {
    name: 'Organic',
    label: 'Sisa Buah/Sayur',
    icon: '🍎',
    color: '#10b981',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><path d="M60 135C75 150 125 150 145 130C155 120 155 90 135 70C115 50 90 55 70 75C50 95 45 120 60 135Z" fill="#10b981" fill-opacity="0.85" stroke="#047857" stroke-width="6"/><path d="M70 75C85 85 105 90 125 85" stroke="#047857" stroke-width="5" stroke-linecap="round"/><path d="M105 50C110 40 125 35 135 40" stroke="#059669" stroke-width="6" stroke-linecap="round"/></svg>`
  },
  {
    name: 'Cardboard',
    label: 'Kardus Karton',
    icon: '📦',
    color: '#d97706',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><path d="M100 35L45 62L100 90L155 62L100 35Z" fill="#d97706" stroke="#92400e" stroke-width="5"/><path d="M45 62V138L100 165V90L45 62Z" fill="#b45309" stroke="#92400e" stroke-width="5"/><path d="M155 62V138L100 165V90L155 62Z" fill="#78350f" stroke="#92400e" stroke-width="5"/></svg>`
  },
  {
    name: 'Metal',
    label: 'Kaleng Logam',
    icon: '🥫',
    color: '#64748b',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="65" y="50" width="70" height="110" rx="10" fill="#94a3b8" stroke="#cbd5e1" stroke-width="6"/><ellipse cx="100" cy="50" rx="35" ry="12" fill="#cbd5e1" stroke="#cbd5e1" stroke-width="4"/><ellipse cx="100" cy="160" rx="35" ry="12" fill="#64748b" stroke="#cbd5e1" stroke-width="4"/><circle cx="100" cy="70" r="6" fill="#334155"/></svg>`
  },
  {
    name: 'Glass',
    label: 'Botol Kaca',
    icon: '🔷',
    color: '#06b6d4',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="85" y="25" width="30" height="35" fill="#22d3ee" fill-opacity="0.6" stroke="#0891b2" stroke-width="5"/><path d="M85 60L65 90V165C65 173 71 180 80 180H120C129 180 135 173 135 165V90L115 60H85Z" fill="#06b6d4" fill-opacity="0.5" stroke="#0891b2" stroke-width="6"/><path d="M78 100L95 150" stroke="#ffffff" stroke-width="5" stroke-linecap="round" stroke-opacity="0.6"/></svg>`
  },
  {
    name: 'Paper',
    label: 'Kertas HVS',
    icon: '📄',
    color: '#3b82f6',
    svg: `<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg"><rect width="200" height="200" fill="#0f172a"/><rect x="55" y="35" width="90" height="130" rx="6" fill="#60a5fa" fill-opacity="0.7" stroke="#2563eb" stroke-width="6"/><line x1="75" y1="65" x2="125" y2="65" stroke="#ffffff" stroke-width="6" stroke-linecap="round"/><line x1="75" y1="95" x2="125" y2="95" stroke="#ffffff" stroke-width="6" stroke-linecap="round"/><line x1="75" y1="125" x2="110" y2="125" stroke="#ffffff" stroke-width="6" stroke-linecap="round"/></svg>`
  }
];

export default function ImageUploader({ onClassify, isLoading }) {
  const [selectedFile, setSelectedFile] = useState(null);
  const [previewUrl, setPreviewUrl] = useState(null);
  const [isDragOver, setIsDragOver] = useState(false);
  const fileInputRef = useRef(null);

  // Handle file selection
  const handleFileChange = (file) => {
    if (!file) return;

    // Validasi tipe file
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

  // Gunakan sample preset sebagai file nyata melalui SVG blob
  const handleSelectPreset = async (preset) => {
    const blob = new Blob([preset.svg], { type: 'image/svg+xml' });
    const file = new File([blob], `${preset.name.toLowerCase()}_sample.png`, { type: 'image/png' });
    handleFileChange(file);
  };

  const handleSubmit = () => {
    if (!selectedFile) return;
    onClassify(selectedFile);
  };

  return (
    <div className="bg-forest-card/90 border border-forest-border rounded-2xl p-6 sm:p-8 backdrop-blur-xl shadow-2xl">
      <div className="text-center mb-6">
        <h2 className="text-2xl sm:text-3xl font-bold text-white tracking-tight">
          Pindai & Klasifikasikan Sampah
        </h2>
        <p className="text-slate-400 text-sm sm:text-base mt-1.5">
          Unggah foto sampah Anda untuk dideteksi oleh model kecerdasan buatan TensorFlow.
        </p>
      </div>

      {/* Hidden File Input */}
      <input
        type="file"
        ref={fileInputRef}
        onChange={(e) => handleFileChange(e.target.files[0])}
        accept="image/jpeg,image/png,image/webp"
        className="hidden"
      />

      {/* Upload & Dropzone Area */}
      <div
        onDrop={handleDrop}
        onDragOver={handleDragOver}
        onDragLeave={handleDragLeave}
        onClick={() => !previewUrl && fileInputRef.current?.click()}
        className={`relative rounded-xl border-2 border-dashed transition-all duration-300 min-h-[280px] flex flex-col items-center justify-center p-6 ${
          previewUrl
            ? 'border-eco-500/40 bg-black/40'
            : isDragOver
            ? 'border-eco-400 bg-eco-950/40 scale-[1.01]'
            : 'border-forest-border hover:border-eco-500/60 bg-forest-dark/40 hover:bg-forest-dark/60 cursor-pointer'
        }`}
      >
        {previewUrl ? (
          <div className="relative w-full flex flex-col items-center">
            {/* Image Preview */}
            <div className="relative max-h-72 max-w-sm rounded-lg overflow-hidden border border-forest-border bg-black/60 shadow-lg">
              <img
                src={previewUrl}
                alt="Preview Sampah"
                className="w-full h-full object-contain max-h-72"
              />
              {isLoading && (
                <div className="absolute inset-0 bg-black/50 backdrop-blur-sm flex flex-col items-center justify-center">
                  <div className="w-12 h-12 border-4 border-eco-400 border-t-transparent rounded-full animate-spin"></div>
                  <span className="text-eco-300 text-sm font-mono mt-3 animate-pulse">
                    Menganalisis Citra...
                  </span>
                </div>
              )}
            </div>

            <div className="mt-3 text-xs text-slate-400 font-mono">
              {selectedFile?.name} ({(selectedFile?.size / 1024).toFixed(1)} KB)
            </div>
          </div>
        ) : (
          <div className="text-center">
            <div className="w-16 h-16 rounded-2xl bg-eco-500/10 border border-eco-500/30 flex items-center justify-center mx-auto mb-4 text-eco-400 group-hover:scale-110 transition-transform">
              <svg className="w-8 h-8" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
                <polyline points="17 8 12 3 7 8"></polyline>
                <line x1="12" y1="3" x2="12" y2="15"></line>
              </svg>
            </div>
            <p className="text-base font-semibold text-slate-200">
              Tarik & Lepas Foto Sampah ke Sini
            </p>
            <p className="text-sm text-slate-400 mt-1">
              atau klik untuk memilih file dari galeri / komputer
            </p>
            <span className="inline-block mt-3 text-xs font-mono text-eco-400/80 bg-eco-950/60 px-2.5 py-1 rounded-full border border-eco-800/40">
              Format: JPG, PNG, WEBP (Maks. 10MB)
            </span>
          </div>
        )}
      </div>

      {/* Action Buttons */}
      <div className="mt-6 flex flex-col sm:flex-row items-center justify-center gap-3">
        <button
          type="button"
          disabled={!selectedFile || isLoading}
          onClick={handleSubmit}
          className={`w-full sm:w-auto px-8 py-3 rounded-xl font-semibold text-sm transition-all duration-200 flex items-center justify-center space-x-2 shadow-lg ${
            !selectedFile || isLoading
              ? 'bg-slate-800 text-slate-500 cursor-not-allowed border border-slate-700/50'
              : 'bg-gradient-to-r from-eco-600 to-teal-600 hover:from-eco-500 hover:to-teal-500 text-white shadow-eco-600/30 hover:scale-[1.02]'
          }`}
        >
          {isLoading ? (
            <>
              <svg className="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
                <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              <span>Sedang Mengklasifikasi...</span>
            </>
          ) : (
            <>
              <svg className="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                <circle cx="12" cy="12" r="10"></circle>
                <circle cx="12" cy="12" r="3"></circle>
              </svg>
              <span>Klasifikasi Sampah</span>
            </>
          )}
        </button>

        {previewUrl && !isLoading && (
          <button
            type="button"
            onClick={handleClear}
            className="w-full sm:w-auto px-5 py-3 rounded-xl font-medium text-sm bg-slate-800/80 hover:bg-slate-700/80 text-slate-300 hover:text-white border border-forest-border transition-colors"
          >
            Ganti Gambar
          </button>
        )}
      </div>

      {/* Preset 1-Click Samples */}
      <div className="mt-8 pt-6 border-t border-forest-border">
        <div className="flex items-center justify-between mb-3">
          <span className="text-xs font-semibold text-slate-400 uppercase tracking-wider">
            Uji Cepat (Klik Sampel Gambar):
          </span>
          <span className="text-xs text-eco-400 font-mono">6 Kategori Siap Tes</span>
        </div>
        <div className="grid grid-cols-3 sm:grid-cols-6 gap-2 sm:gap-3">
          {SAMPLE_PRESETS.map((preset) => (
            <button
              key={preset.name}
              type="button"
              onClick={() => handleSelectPreset(preset)}
              className="group p-2.5 rounded-xl bg-forest-dark/70 hover:bg-eco-950/40 border border-forest-border hover:border-eco-500/50 transition-all flex flex-col items-center text-center"
              title={`Pilih sampel ${preset.label}`}
            >
              <span className="text-2xl mb-1 group-hover:scale-125 transition-transform">
                {preset.icon}
              </span>
              <span className="text-xs font-medium text-slate-300 group-hover:text-eco-300">
                {preset.name}
              </span>
            </button>
          ))}
        </div>
      </div>
    </div>
  );
}
