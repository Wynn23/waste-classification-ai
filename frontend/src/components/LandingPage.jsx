import React, { useState } from 'react';

const APK_INFO = {
  filename: 'WasteAI-v1.0.0.apk',
  url: `${import.meta.env.BASE_URL}downloads/WasteAI.apk`,
  version: 'v1.0.0',
  sizeLabel: '47.3 MB',
  minAndroid: 'Android 6.0+',
};

const FEATURES = [
  {
    num: '01',
    title: 'Kamera & Galeri Instan',
    desc: 'Ambil foto langsung dari kamera ponsel atau pilih gambar dari galeri lengkap dengan fitur potong (crop) agar objek lebih fokus.',
  },
  {
    num: '02',
    title: '12 Kategori Material AI',
    desc: 'Didukung model TensorFlow MobileNetV2 yang mengenali plastik, organik, kardus, kertas, logam, baterai B3, tekstil, sepatu, residu, dan 3 jenis kaca.',
  },
  {
    num: '03',
    title: 'Rekomendasi Wadah & 3R',
    desc: 'Setiap hasil pemindaian menampilkan warna tempat sampah yang sesuai, estimasi waktu terurai, serta tips daur ulang praktis.',
  },
  {
    num: '04',
    title: 'Riwayat & Poin Kontribusi',
    desc: 'Setiap pemilahan tercatat ke database SQLite dan memberi poin aktivitas untuk naik level serta menukar hadiah ramah lingkungan.',
  },
];

const CATEGORIES_PREVIEW = [
  { name: 'biological', label: 'Organik', color: '#2E7D4F' },
  { name: 'plastic', label: 'Plastik', color: '#C98A00' },
  { name: 'paper', label: 'Kertas', color: '#2F6FB0' },
  { name: 'cardboard', label: 'Kardus', color: '#B4701E' },
  { name: 'metal', label: 'Logam', color: '#5E6A66' },
  { name: 'white-glass', label: 'Kaca Bening', color: '#1F7F7D' },
  { name: 'brown-glass', label: 'Kaca Cokelat', color: '#6B4423' },
  { name: 'green-glass', label: 'Kaca Hijau', color: '#3B7A3B' },
  { name: 'battery', label: 'Baterai B3', color: '#B93B25' },
  { name: 'clothes', label: 'Tekstil', color: '#A83E6B' },
  { name: 'shoes', label: 'Sepatu', color: '#6B4FA0' },
  { name: 'trash', label: 'Residu', color: '#4A4F4C' },
];

const INSTALL_STEPS = [
  {
    step: '1',
    title: 'Unduh file APK',
    detail: 'Tekan tombol Download APK Android di halaman ini untuk menyimpan file WasteAI-v1.0.0.apk ke penyimpanan ponsel Anda.',
  },
  {
    step: '2',
    title: 'Izinkan sumber tidak dikenal & install',
    detail: 'Buka file APK dari notifikasi unduhan atau File Manager. Jika Android meminta izin instalasi di luar Play Store, aktifkan "Izinkan dari sumber ini".',
  },
  {
    step: '3',
    title: 'Buka aplikasi & atur alamat server',
    detail: 'Masuk ke menu Pengaturan di aplikasi jika menggunakan backend lokal: gunakan IP Wi-Fi laptop (mis. http://192.168.1.10:8000) pada HP fisik, atau http://10.0.2.2:8000 pada Emulator.',
  },
];

export default function LandingPage({ onStartScan, onViewClasses, onViewRewards, backendStatus }) {
  const [downloadStarted, setDownloadStarted] = useState(false);

  const handleDownloadClick = () => {
    setDownloadStarted(true);
    setTimeout(() => setDownloadStarted(false), 5000);
  };

  const scrollToInstall = () => {
    const el = document.getElementById('apk-download-section');
    el?.scrollIntoView({ behavior: 'smooth', block: 'start' });
  };

  return (
    <div className="space-y-12 sm:space-y-16">
      {/* Hero Section */}
      <section className="grid gap-8 lg:grid-cols-[1.08fr_0.92fr] lg:items-center">
        <div>
          <div className="mb-5 inline-flex flex-wrap items-center gap-2 border-2 border-ink bg-panel px-3 py-1.5">
            <span
              className={`h-2.5 w-2.5 ${backendStatus?.online ? 'bg-signal animate-pulseDot' : 'bg-plastic'}`}
              aria-hidden="true"
            />
            <span className="text-micro font-extrabold uppercase tracking-wider">
              WasteAI Mobile {APK_INFO.version} · 12 Kategori AI
            </span>
          </div>

          <h1 className="text-display font-extrabold">
            Pilah sampah cerdas dari ponsel atau browser.
          </h1>

          <p className="mt-5 max-w-xl text-base leading-relaxed text-ink-soft">
            Foto satu jenis sampah dan biarkan model kecerdasan buatan mengenali materialnya dalam hitungan detik. Unduh aplikasi Android untuk pemindaian praktis di mana saja, atau coba langsung di web.
          </p>

          {/* CTA Buttons */}
          <div className="mt-7 flex flex-wrap items-center gap-3.5">
            <a
              href={APK_INFO.url}
              download={APK_INFO.filename}
              onClick={handleDownloadClick}
              className="inline-flex items-center gap-3 border-2 border-ink bg-signal px-5 py-3.5 text-sm font-extrabold text-ink shadow-[5px_5px_0_0_#122A1C] transition-all hover:translate-x-[2px] hover:translate-y-[2px] hover:shadow-[3px_3px_0_0_#122A1C]"
            >
              <svg className="h-5 w-5 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
                <polyline points="7 10 12 15 17 10" />
                <line x1="12" y1="15" x2="12" y2="3" />
              </svg>
              <span>Download APK Android</span>
              <span className="border-l-2 border-ink/30 pl-2.5 text-micro font-bold tabular-nums">
                {APK_INFO.sizeLabel}
              </span>
            </a>

            <button
              type="button"
              onClick={onStartScan}
              className="inline-flex items-center gap-2.5 border-2 border-ink bg-ink px-5 py-3.5 text-sm font-extrabold text-panel shadow-[5px_5px_0_0_#7BC043] transition-all hover:translate-x-[2px] hover:translate-y-[2px] hover:shadow-[3px_3px_0_0_#7BC043] focus-on-dark"
            >
              <span>Coba di Web</span>
              <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                <line x1="5" y1="12" x2="19" y2="12" />
                <polyline points="12 5 19 12 12 19" />
              </svg>
            </button>

            <button
              type="button"
              onClick={scrollToInstall}
              className="border-2 border-ink/25 bg-panel px-4 py-3.5 text-small font-bold text-ink-soft transition-colors hover:border-ink hover:text-ink"
            >
              Cara install APK
            </button>
          </div>

          {downloadStarted && (
            <div className="mt-4 flex items-center gap-2.5 border-2 border-ink bg-panel p-3 animate-fadeIn">
              <span className="h-4 w-1.5 shrink-0 bg-organic" aria-hidden="true" />
              <p className="text-small font-semibold">
                Mengunduh <span className="font-extrabold">{APK_INFO.filename}</span> ({APK_INFO.sizeLabel}). Cek folder Unduhan perangkat Anda setelah selesai.
              </p>
            </div>
          )}

          {/* Quick Spec Strip */}
          <dl className="mt-8 grid grid-cols-3 border-t-2 border-ink pt-5 gap-4">
            <div>
              <dt className="text-micro font-bold uppercase tracking-wider text-ink-soft">Kategori</dt>
              <dd className="mt-1 archivo-expanded text-xl font-extrabold tabular-nums">12 Kelas</dd>
            </div>
            <div>
              <dt className="text-micro font-bold uppercase tracking-wider text-ink-soft">Ukuran APK</dt>
              <dd className="mt-1 archivo-expanded text-xl font-extrabold tabular-nums">{APK_INFO.sizeLabel}</dd>
            </div>
            <div>
              <dt className="text-micro font-bold uppercase tracking-wider text-ink-soft">Platform</dt>
              <dd className="mt-1 archivo-expanded text-xl font-extrabold">{APK_INFO.minAndroid}</dd>
            </div>
          </dl>
        </div>

        {/* Mobile App Mockup Card */}
        <div className="border-2 border-ink bg-panel shadow-[8px_8px_0_0_#122A1C]">
          <div className="flex items-center justify-between border-b-2 border-ink bg-ink px-4 py-3 text-panel">
            <div className="flex items-center gap-2">
              <span className="h-2.5 w-2.5 bg-signal" aria-hidden="true" />
              <span className="archivo-expanded text-small font-extrabold tracking-wide">WASTEAI MOBILE PREVIEW</span>
            </div>
            <span className="border border-panel/30 px-2 py-0.5 text-micro font-bold text-signal">
              {APK_INFO.version}
            </span>
          </div>

          <div className="space-y-4 p-5">
            {/* Simulated Phone Scan Card */}
            <div className="border-2 border-ink bg-concrete/50 p-4">
              <div className="flex items-center justify-between text-micro font-bold uppercase tracking-wider text-ink-soft">
                <span>Simulasi Hasil Pindai</span>
                <span>MobileNetV2 · 12 Kelas</span>
              </div>
              <div className="mt-3 flex items-center justify-between gap-4 border-2 border-ink bg-panel p-3.5">
                <div className="flex items-center gap-3">
                  <span
                    className="grid h-11 w-11 shrink-0 place-items-center border-2 border-ink text-panel font-extrabold text-sm"
                    style={{ backgroundColor: '#2E7D4F' }}
                  >
                    BIO
                  </span>
                  <div>
                    <p className="text-sm font-extrabold">Biological (Organik)</p>
                    <p className="text-micro font-semibold text-ink-soft">Tempat Sampah Hijau · 2–4 minggu</p>
                  </div>
                </div>
                <span className="border-2 border-ink bg-signal px-2.5 py-1 text-small font-extrabold tabular-nums">
                  99.4%
                </span>
              </div>
              <div className="mt-3 grid grid-cols-2 gap-2.5 text-micro">
                <div className="border border-ink/25 bg-panel px-3 py-2">
                  <span className="block font-bold text-ink-soft">Input Mobile</span>
                  <span className="mt-0.5 block font-extrabold">Kamera + Galeri + Crop</span>
                </div>
                <div className="border border-ink/25 bg-panel px-3 py-2">
                  <span className="block font-bold text-ink-soft">Edukasi</span>
                  <span className="mt-0.5 block font-extrabold">Panduan 12 Kategori & 3R</span>
                </div>
              </div>
            </div>

            {/* Direct APK Box */}
            <div className="flex flex-col gap-3 border-2 border-ink bg-concrete/30 p-4 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <p className="text-small font-extrabold">Siap dipasang di Android</p>
                <p className="text-micro text-ink-soft">
                  File rilis resmi: <span className="font-bold text-ink">{APK_INFO.filename}</span>
                </p>
              </div>
              <a
                href={APK_INFO.url}
                download={APK_INFO.filename}
                onClick={handleDownloadClick}
                className="inline-flex shrink-0 items-center justify-center gap-2 border-2 border-ink bg-signal px-4 py-2 text-small font-extrabold text-ink transition-colors hover:bg-signal-deep hover:text-panel"
              >
                <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" aria-hidden="true">
                  <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
                  <polyline points="7 10 12 15 17 10" />
                  <line x1="12" y1="15" x2="12" y2="3" />
                </svg>
                Unduh APK
              </a>
            </div>
          </div>
        </div>
      </section>

      {/* Feature Grid */}
      <section className="space-y-5">
        <div className="flex flex-wrap items-end justify-between gap-4 border-b-2 border-ink pb-3">
          <div>
            <p className="text-micro font-extrabold uppercase tracking-wider text-ink-soft">Fitur Aplikasi</p>
            <h2 className="text-h2 font-extrabold">Satu ekosistem Web & Android.</h2>
          </div>
          <button
            type="button"
            onClick={onViewRewards}
            className="text-small font-bold underline decoration-2 underline-offset-4 hover:text-organic"
          >
            Lihat sistem poin & rewards
          </button>
        </div>

        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {FEATURES.map((feat) => (
            <article
              key={feat.num}
              className="flex flex-col justify-between border-2 border-ink bg-panel p-5 shadow-[4px_4px_0_0_#122A1C]"
            >
              <div>
                <span className="inline-block border-2 border-ink bg-signal px-2 py-0.5 text-micro font-extrabold tabular-nums">
                  {feat.num}
                </span>
                <h3 className="mt-3 text-h3 font-extrabold">{feat.title}</h3>
                <p className="mt-2 text-small leading-relaxed text-ink-soft">{feat.desc}</p>
              </div>
            </article>
          ))}
        </div>
      </section>

      {/* 12 Categories Strip */}
      <section className="border-2 border-ink bg-panel p-5 sm:p-6 shadow-[6px_6px_0_0_#122A1C]">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b-2 border-ink/15 pb-4">
          <div>
            <h2 className="text-h3 font-extrabold">12 Kategori Sampah Didukung</h2>
            <p className="mt-0.5 text-small text-ink-soft">
              Dilatih menggunakan dataset Garbage Classification (12 classes) dengan akurasi tinggi.
            </p>
          </div>
          <button
            type="button"
            onClick={onViewClasses}
            className="border-2 border-ink bg-concrete px-3.5 py-1.5 text-small font-bold transition-colors hover:bg-signal"
          >
            Buka panduan lengkap
          </button>
        </div>

        <div className="mt-4 grid grid-cols-2 gap-2.5 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-6">
          {CATEGORIES_PREVIEW.map((cat) => (
            <div
              key={cat.name}
              className="flex items-center gap-2.5 border-2 border-ink/20 bg-concrete/30 px-3 py-2"
            >
              <span
                className="h-3.5 w-3.5 shrink-0 border border-ink"
                style={{ backgroundColor: cat.color }}
                aria-hidden="true"
              />
              <div className="min-w-0">
                <p className="truncate text-small font-bold">{cat.label}</p>
                <p className="truncate text-micro text-ink-soft">{cat.name}</p>
              </div>
            </div>
          ))}
        </div>
      </section>

      {/* APK Download & Installation Guide */}
      <section
        id="apk-download-section"
        className="scroll-mt-24 border-2 border-ink bg-panel shadow-[8px_8px_0_0_#122A1C]"
      >
        <div className="grid lg:grid-cols-[1.15fr_0.85fr]">
          {/* Steps */}
          <div className="border-b-2 border-ink p-6 sm:p-8 lg:border-b-0 lg:border-r-2">
            <span className="inline-block border-2 border-ink bg-concrete px-2.5 py-0.5 text-micro font-extrabold uppercase tracking-wider">
              Panduan Instalasi Android
            </span>
            <h2 className="mt-3 text-h2 font-extrabold">
              Download & langsung install di HP Anda.
            </h2>

            <ol className="mt-6 space-y-4">
              {INSTALL_STEPS.map((item) => (
                <li key={item.step} className="flex gap-3.5">
                  <span className="grid h-7 w-7 shrink-0 place-items-center border-2 border-ink bg-signal text-small font-extrabold tabular-nums">
                    {item.step}
                  </span>
                  <div>
                    <h3 className="text-sm font-extrabold">{item.title}</h3>
                    <p className="mt-0.5 text-small leading-relaxed text-ink-soft">{item.detail}</p>
                  </div>
                </li>
              ))}
            </ol>
          </div>

          {/* Download Action Box */}
          <div className="flex flex-col justify-between bg-ink p-6 text-panel sm:p-8">
            <div>
              <span className="text-micro font-extrabold uppercase tracking-wider text-signal">
                Paket Rilis Resmi
              </span>
              <h3 className="mt-2 archivo-expanded text-2xl font-extrabold">
                {APK_INFO.filename}
              </h3>
              <p className="mt-2 text-small text-panel/75">
                Sudah termasuk model UI 12 kategori, panduan 3R lengkap, riwayat pemilahan, serta pengaturan URL backend yang fleksibel.
              </p>

              <dl className="mt-5 space-y-2 border-t border-panel/20 pt-4 text-small">
                <div className="flex justify-between">
                  <dt className="text-panel/70">Versi Aplikasi</dt>
                  <dd className="font-bold">{APK_INFO.version}</dd>
                </div>
                <div className="flex justify-between">
                  <dt className="text-panel/70">Ukuran Berkas</dt>
                  <dd className="font-bold tabular-nums">{APK_INFO.sizeLabel}</dd>
                </div>
                <div className="flex justify-between">
                  <dt className="text-panel/70">Minimal OS</dt>
                  <dd className="font-bold">{APK_INFO.minAndroid}</dd>
                </div>
                <div className="flex justify-between">
                  <dt className="text-panel/70">Format</dt>
                  <dd className="font-bold">Android APK (Release)</dd>
                </div>
              </dl>
            </div>

            <div className="mt-6 space-y-2.5">
              <a
                href={APK_INFO.url}
                download={APK_INFO.filename}
                onClick={handleDownloadClick}
                className="flex w-full items-center justify-center gap-2.5 border-2 border-signal bg-signal px-5 py-3.5 text-sm font-extrabold text-ink transition-colors hover:bg-panel focus-on-dark"
              >
                <svg className="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                  <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
                  <polyline points="7 10 12 15 17 10" />
                  <line x1="12" y1="15" x2="12" y2="3" />
                </svg>
                <span>Download {APK_INFO.filename}</span>
              </a>

              <button
                type="button"
                onClick={onStartScan}
                className="flex w-full items-center justify-center border-2 border-panel/30 px-5 py-2.5 text-small font-bold text-panel transition-colors hover:border-panel hover:bg-panel/10 focus-on-dark"
              >
                Atau gunakan versi Web sekarang
              </button>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
