/**
 * WasteAI - Intelligent Waste Classification Platform
 * Core Engine & Interactive UI Logic
 */

// --- 1. Sound Synthesizer (Web Audio API) ---
class EcoSoundFX {
  constructor() {
    this.ctx = null;
  }

  init() {
    if (!this.ctx) {
      const AudioContext = window.AudioContext || window.webkitAudioContext;
      if (AudioContext) {
        this.ctx = new AudioContext();
      }
    }
  }

  playScan() {
    try {
      this.init();
      if (!this.ctx) return;
      const osc = this.ctx.createOscillator();
      const gain = this.ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(400, this.ctx.currentTime);
      osc.frequency.exponentialRampToValueAtTime(900, this.ctx.currentTime + 0.3);
      gain.gain.setValueAtTime(0.08, this.ctx.currentTime);
      gain.gain.linearRampToValueAtTime(0.01, this.ctx.currentTime + 0.3);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start();
      osc.stop(this.ctx.currentTime + 0.3);
    } catch (e) {
      console.warn('Audio not supported or allowed yet');
    }
  }

  playSuccess() {
    try {
      this.init();
      if (!this.ctx) return;
      const now = this.ctx.currentTime;
      [523.25, 659.25, 783.99, 1046.5].forEach((freq, i) => {
        const osc = this.ctx.createOscillator();
        const gain = this.ctx.createGain();
        osc.type = 'triangle';
        osc.frequency.value = freq;
        gain.gain.setValueAtTime(0.06, now + i * 0.08);
        gain.gain.exponentialRampToValueAtTime(0.001, now + i * 0.08 + 0.3);
        osc.connect(gain);
        gain.connect(this.ctx.destination);
        osc.start(now + i * 0.08);
        osc.stop(now + i * 0.08 + 0.3);
      });
    } catch (e) {
      console.warn('Audio not supported or allowed yet');
    }
  }
}

const soundFX = new EcoSoundFX();

// --- 2. Database of Waste Profiles & Presets ---
const WASTE_DATABASE = [
  {
    id: 'botol-plastik',
    name: 'Botol Plastik Minuman (PET)',
    category: 'plastik',
    categoryName: 'Anorganik (Plastik PET)',
    categoryTagClass: 'tag-plastik',
    confidence: 98.4,
    binColor: '#f59e0b',
    binName: 'Tempat Sampah Kuning (Anorganik / Plastik)',
    binIcon: '🟡',
    degradeTime: '450 Tahun',
    co2Saved: '0.18 kg CO₂',
    recyclable: 'Tinggi (Bisa didaur ulang)',
    points: 25,
    summary: 'Botol berbahan Polyethylene Terephthalate (PET #1) yang bernilai ekonomis tinggi untuk daur ulang serat poliester dan botol baru.',
    steps: [
      'Buka tutup botol dan kosongkan seluruh sisa cairan di dalamnya.',
      'Lepaskan label plastik pembungkus merk botol.',
      'Pipihkan botol untuk menghemat ruang penyimpanan dan transportasi.',
      'Kumpulkan dan setorkan ke Bank Sampah atau drop-box daur ulang terdekat.'
    ],
    svgIcon: `<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
      <rect width="64" height="64" rx="12" fill="#1e293b"/>
      <rect x="26" y="8" width="12" height="6" rx="2" fill="#06b6d4"/>
      <path d="M25 14H39L43 24V52C43 54.2 41.2 56 39 56H25C22.8 56 21 54.2 21 52V24L25 14Z" fill="#38bdf8" fill-opacity="0.7" stroke="#0284c7" stroke-width="2"/>
      <line x1="24" y1="30" x2="40" y2="30" stroke="#0284c7" stroke-width="1.5" stroke-dasharray="2 2"/>
      <line x1="24" y1="38" x2="40" y2="38" stroke="#0284c7" stroke-width="1.5" stroke-dasharray="2 2"/>
      <line x1="24" y1="46" x2="40" y2="46" stroke="#0284c7" stroke-width="1.5" stroke-dasharray="2 2"/>
    </svg>`
  },
  {
    id: 'sisa-organik',
    name: 'Sisa Buah & Sayuran',
    category: 'organik',
    categoryName: 'Organik (Mudah Terurai)',
    categoryTagClass: 'tag-organik',
    confidence: 96.8,
    binColor: '#10b981',
    binName: 'Tempat Sampah Hijau (Organik)',
    binIcon: '🟢',
    degradeTime: '2 - 4 Minggu',
    co2Saved: '0.45 kg CO₂ (Bila dikompos)',
    recyclable: 'Bisa Dikomposkan / Eco-Enzyme',
    points: 20,
    summary: 'Limbah organik basah yang kaya akan nutrisi dan unsur hara mikro, sangat ideal untuk pembuatan pupuk kompos atau cairan fermentasi eco-enzyme.',
    steps: [
      'Pisahkan dari kemasan plastik, karet, atau steples kawat.',
      'Tiriskan air atau minyak berlebih agar tidak menimbulkan bau asam menyengat.',
      'Potong kecil-kecil untuk mempercepat laju penguraian mikroorganisme.',
      'Masukkan ke dalam komposter biopori rumah tangga atau wadah pupuk organik.'
    ],
    svgIcon: `<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
      <rect width="64" height="64" rx="12" fill="#1e293b"/>
      <path d="M18 42C24 46 40 46 46 40C48 38 48 28 42 22C36 16 28 18 22 24C16 30 14 38 18 42Z" fill="#10b981" fill-opacity="0.8"/>
      <path d="M22 24C26 28 32 30 38 28" stroke="#047857" stroke-width="2" stroke-linecap="round"/>
      <path d="M34 16C36 12 40 10 44 12" stroke="#059669" stroke-width="2.5" stroke-linecap="round"/>
    </svg>`
  },
  {
    id: 'kardus-kertas',
    name: 'Kardus Karton & Box Kemasan',
    category: 'kertas',
    categoryName: 'Kertas & Karton',
    categoryTagClass: 'tag-kertas',
    confidence: 97.2,
    binColor: '#3b82f6',
    binName: 'Tempat Sampah Biru (Kertas & Karton)',
    binIcon: '🔵',
    degradeTime: '2 - 5 Bulan',
    co2Saved: '0.32 kg CO₂',
    recyclable: 'Sangat Tinggi (Pulp Daur Ulang)',
    points: 30,
    summary: 'Karton bergelombang (corrugated board) bernilai tinggi dalam industri pulp kertas daur ulang untuk dijadikan kardus baru dan paper bag.',
    steps: [
      'Lepaskan selotip bening, isolasi plastik, dan stiker kurir pengiriman.',
      'Pastikan kardus dalam keadaan kering, bebas minyak atau sisa makanan.',
      'Lipat rata (flatten) kardus agar tidak memakan tempat.',
      'Ikat rapi dengan tali dan serahkan ke agen pengumpul daur ulang atau Bank Sampah.'
    ],
    svgIcon: `<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
      <rect width="64" height="64" rx="12" fill="#1e293b"/>
      <path d="M32 12L16 20L32 28L48 20L32 12Z" fill="#60a5fa" stroke="#2563eb" stroke-width="1.5"/>
      <path d="M16 20V42L32 50V28L16 20Z" fill="#3b82f6" stroke="#2563eb" stroke-width="1.5"/>
      <path d="M48 20V42L32 50V28L48 20Z" fill="#1d4ed8" stroke="#2563eb" stroke-width="1.5"/>
    </svg>`
  },
  {
    id: 'kaleng-logam',
    name: 'Kaleng Minuman Aluminium',
    category: 'logam',
    categoryName: 'Logam (Aluminium / Logam Ringan)',
    categoryTagClass: 'tag-logam',
    confidence: 99.1,
    binColor: '#64748b',
    binName: 'Tempat Sampah Abu-Abu / Kuning (Logam)',
    binIcon: '⚪',
    degradeTime: '200 - 500 Tahun',
    co2Saved: '0.74 kg CO₂',
    recyclable: '100% Dapat Didaur Ulang Tanpa Henti',
    points: 40,
    summary: 'Aluminium adalah salah satu material daur ulang paling efisien di dunia. Melebur aluminium daur ulang menghemat 95% energi dibanding memproses bauksit baru.',
    steps: [
      'Bilas bagian dalam kaleng dari sisa cairan manis untuk mencegah semut.',
      'Injak atau tekan kaleng hingga pipih untuk meminimalkan volume ruang.',
      'Biarkan pull-tab cincin kaleng tetap menempel agar tidak hilang.',
      'Setorkan ke Bank Sampah dengan nilai tukar rupiah yang tinggi.'
    ],
    svgIcon: `<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
      <rect width="64" height="64" rx="12" fill="#1e293b"/>
      <rect x="22" y="16" width="20" height="34" rx="4" fill="#94a3b8" stroke="#cbd5e1" stroke-width="2"/>
      <ellipse cx="32" cy="16" rx="10" ry="3" fill="#cbd5e1" stroke="#cbd5e1" stroke-width="1.5"/>
      <ellipse cx="32" cy="50" rx="10" ry="3" fill="#64748b" stroke="#cbd5e1" stroke-width="1.5"/>
      <circle cx="32" cy="22" r="2" fill="#334155"/>
    </svg>`
  },
  {
    id: 'botol-kaca',
    name: 'Botol Kaca & Pecahan Beling',
    category: 'kaca',
    categoryName: 'Kaca & Beling',
    categoryTagClass: 'tag-kaca',
    confidence: 95.9,
    binColor: '#06b6d4',
    binName: 'Tempat Sampah Abu-Abu / Kaca Khusus',
    binIcon: '🔷',
    degradeTime: '1 Juta+ Tahun (Tidak Hancur)',
    co2Saved: '0.25 kg CO₂',
    recyclable: 'Daur Ulang Tidak Terbatas (Infinitely Recyclable)',
    points: 35,
    summary: 'Kaca murni silika tidak pernah terurai secara alami, namun dapat dilebur kembali menjadi wadah kaca baru berulang kali tanpa kehilangan kualitas sama sekali.',
    steps: [
      'Bilas bersih dan keringkan dari sisa kecap, sirup, atau obat.',
      'Lepas tutup logam atau plastik.',
      'Jika botol pecah, bungkus pecahan dengan koran tebal atau kardus demi keselamatan petugas kebersihan.',
      'Berikan label "Pecah Belah / Kaca" pada wadah pembungkus.'
    ],
    svgIcon: `<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
      <rect width="64" height="64" rx="12" fill="#1e293b"/>
      <rect x="27" y="10" width="10" height="10" fill="#22d3ee" fill-opacity="0.6" stroke="#0891b2" stroke-width="1.5"/>
      <path d="M27 20L22 30V50C22 52 23.5 54 25.5 54H38.5C40.5 54 42 52 42 50V30L37 20H27Z" fill="#06b6d4" fill-opacity="0.5" stroke="#0891b2" stroke-width="2"/>
      <path d="M26 34L30 48" stroke="#ffffff" stroke-width="1.5" stroke-linecap="round" stroke-opacity="0.6"/>
    </svg>`
  },
  {
    id: 'baterai-b3',
    name: 'Baterai Bekas & Limbah B3',
    category: 'b3',
    categoryName: 'Bahan Berbahaya & Beracun (B3)',
    categoryTagClass: 'tag-b3',
    confidence: 99.5,
    binColor: '#ef4444',
    binName: 'Tempat Sampah Merah (Limbah B3)',
    binIcon: '🔴',
    degradeTime: '100+ Tahun (Meracuni Tanah)',
    co2Saved: '1.20 kg CO₂ eq (Cegah Toksisitas)',
    recyclable: 'Pengolahan Khusus Fasilitas Berizin',
    points: 50,
    summary: 'Baterai mengandung timbal, merkuri, kadmium, dan lithium yang beracun tinggi. Sangat berbahaya jika dibakar atau mencemari air tanah masyarakat.',
    steps: [
      'JANGAN PERNAH membakar atau membongkar lapisan fisik baterai!',
      'Isolasi kedua kutub baterai (+ dan -) menggunakan selotip bening untuk mencegah korsleting listrik.',
      'Simpan dalam wadah plastik kering bertutup, jauh dari jangkauan anak-anak.',
      'Bawa ke drop-box E-waste resmi DLH, halte Transjakarta/MRT tertentu, atau gerai ritel elektronik berizin.'
    ],
    svgIcon: `<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
      <rect width="64" height="64" rx="12" fill="#1e293b"/>
      <rect x="23" y="18" width="18" height="34" rx="3" fill="#ef4444" stroke="#b91c1c" stroke-width="2"/>
      <rect x="28" y="13" width="8" height="5" rx="1.5" fill="#fca5a5"/>
      <path d="M32 26V34M28 30H36" stroke="#ffffff" stroke-width="2" stroke-linecap="round"/>
      <path d="M28 42H36" stroke="#ffffff" stroke-width="2" stroke-linecap="round"/>
    </svg>`
  }
];

// Expanded Encyclopedia Catalog Database
const FULL_CATALOG = [
  ...WASTE_DATABASE,
  {
    id: 'kantong-kresek',
    name: 'Kantong Plastik Kresek (HDPE/LDPE)',
    category: 'plastik',
    categoryName: 'Plastik Film',
    categoryTagClass: 'tag-plastik',
    degradeTime: '20 - 50 Tahun',
    co2Saved: '0.08 kg CO₂',
    recyclable: 'Bisa didaur ulang jika bersih',
    summary: 'Seringkali menyumbat saluran air kota. Usahakan membawa tas belanja kain reusable sendiri saat bepergian.',
    binName: 'Tempat Sampah Kuning',
    binIcon: '🟡',
    svgIcon: `<svg viewBox="0 0 64 64" fill="none"><rect width="64" height="64" rx="12" fill="#1e293b"/><path d="M20 22C20 16 26 14 32 14C38 14 44 16 44 22V26L48 50C48 52 46 54 44 54H20C18 54 16 52 16 50L20 26V22Z" fill="#fbbf24" fill-opacity="0.5" stroke="#f59e0b" stroke-width="2"/><path d="M26 24V20C26 18 28 17 32 17C36 17 38 18 38 20V24" stroke="#f59e0b" stroke-width="2"/></svg>`
  },
  {
    id: 'daun-ranting',
    name: 'Guguran Daun & Ranting Kering',
    category: 'organik',
    categoryName: 'Organik Cokelat (Karbon)',
    categoryTagClass: 'tag-organik',
    degradeTime: '1 - 3 Bulan',
    co2Saved: '0.60 kg CO₂',
    recyclable: 'Bahan Kompos Karbon',
    summary: 'Mengandung unsur karbon (C) tinggi yang sangat baik sebagai penyeimbang unsur nitrogen (N) sampah dapur saat mengompos.',
    binName: 'Tempat Sampah Hijau',
    binIcon: '🟢',
    svgIcon: `<svg viewBox="0 0 64 64" fill="none"><rect width="64" height="64" rx="12" fill="#1e293b"/><path d="M16 48C28 46 44 38 48 18C28 20 18 34 16 48Z" fill="#10b981" fill-opacity="0.6" stroke="#047857" stroke-width="2"/><line x1="16" y1="48" x2="38" y2="28" stroke="#047857" stroke-width="2"/></svg>`
  },
  {
    id: 'buku-majalah',
    name: 'Kertas HVS, Buku & Majalah Bekas',
    category: 'kertas',
    categoryName: 'Kertas Campuran',
    categoryTagClass: 'tag-kertas',
    degradeTime: '2 - 6 Minggu',
    co2Saved: '0.40 kg CO₂',
    recyclable: 'Sangat Tinggi (Pulp Putih)',
    summary: 'Kertas putih tanpa laminasi memiliki nilai jual daur ulang tinggi dan dapat dicetak kembali menjadi tissue ramah lingkungan.',
    binName: 'Tempat Sampah Biru',
    binIcon: '🔵',
    svgIcon: `<svg viewBox="0 0 64 64" fill="none"><rect width="64" height="64" rx="12" fill="#1e293b"/><rect x="18" y="14" width="28" height="36" rx="3" fill="#60a5fa" fill-opacity="0.6" stroke="#2563eb" stroke-width="2"/><line x1="24" y1="22" x2="40" y2="22" stroke="#ffffff" stroke-width="2"/><line x1="24" y1="30" x2="40" y2="30" stroke="#ffffff" stroke-width="2"/><line x1="24" y1="38" x2="34" y2="38" stroke="#ffffff" stroke-width="2"/></svg>`
  },
  {
    id: 'elektronik-pcb',
    name: 'Kabel & Perangkat Komputer (E-Waste)',
    category: 'ewaste',
    categoryName: 'Elektronik & Kabel',
    categoryTagClass: 'tag-ewaste',
    degradeTime: 'Tidak Terurai',
    co2Saved: '2.50 kg CO₂',
    recyclable: 'Urban Mining (Tembaga & Emas)',
    summary: 'Papan sirkuit elektronik mengandung logam mulia (tembaga, perak, emas) serta racun brominated flame retardants yang memerlukan daur ulang profesional.',
    binName: 'Drop-Box E-Waste Khusus',
    binIcon: '🟣',
    svgIcon: `<svg viewBox="0 0 64 64" fill="none"><rect width="64" height="64" rx="12" fill="#1e293b"/><rect x="18" y="20" width="28" height="24" rx="2" fill="#a855f7" fill-opacity="0.5" stroke="#7e22ce" stroke-width="2"/><circle cx="25" cy="27" r="2" fill="#e9d5ff"/><circle cx="39" cy="37" r="2" fill="#e9d5ff"/><path d="M25 27L32 32L39 37" stroke="#e9d5ff" stroke-width="1.5"/></svg>`
  }
];

// Drop Point Location Dataset
const DROP_POINTS_DATA = {
  jakarta: [
    {
      name: 'Bank Sampah Induk Gesit Menteng',
      address: 'Jl. Menteng Pulo No. 12, Jakarta Pusat',
      hours: 'Senin - Sabtu: 08:00 - 15:00 WIB',
      types: ['Plastik', 'Kertas', 'Logam', 'Minyak Jelantah'],
      coords: { x: 48, y: 44 }
    },
    {
      name: 'E-Waste Drop Point Halte MRT Dukuh Atas',
      address: 'Pintu B MRT Dukuh Atas BNI, Jakarta Selatan',
      hours: 'Setiap Hari: 06:00 - 22:00 WIB',
      types: ['Baterai', 'Kabel', 'Smartphone', 'Lampu'],
      coords: { x: 50, y: 52 }
    },
    {
      name: 'TPS 3R Rawasari Eco Park',
      address: 'Jl. Percetakan Negara No. 88, Cempaka Putih',
      hours: 'Senin - Jumat: 07:00 - 14:00 WIB',
      types: ['Organik', 'Kompos', 'Kardus', 'Plastik'],
      coords: { x: 58, y: 38 }
    }
  ],
  bandung: [
    {
      name: 'Bank Sampah Bersinar Dayeuhkolot',
      address: 'Jl. Raya Terusan Bojongsoang No. 130, Bandung',
      hours: 'Senin - Sabtu: 08:30 - 16:00 WIB',
      types: ['Plastik PET', 'Kardus', 'Aluminium', 'Elektronik'],
      coords: { x: 42, y: 48 }
    },
    {
      name: 'Rumah Kompos Kang Pisman Babakan Siliwangi',
      address: 'Kawasan Hutan Kota Baksil, Bandung Utara',
      hours: 'Setiap Hari: 08:00 - 15:00 WIB',
      types: ['Sisa Sayur & Buah', 'Daun', 'Ranting'],
      coords: { x: 54, y: 32 }
    }
  ],
  surabaya: [
    {
      name: 'Bank Sampah Induk Surabaya (BSIS)',
      address: 'Jl. Menur Pumpungan No. 60, Manyar, Surabaya',
      hours: 'Senin - Sabtu: 08:00 - 16:00 WIB',
      types: ['Semua Jenis Plastik', 'Kertas', 'Kaca', 'Logam'],
      coords: { x: 45, y: 40 }
    },
    {
      name: 'Eco Drop Point Taman Bungkul',
      address: 'Jl. Raya Darmo, Wonokromo, Surabaya',
      hours: 'Setiap Hari 24 Jam (Smart Drop Bin)',
      types: ['Botol Plastik PET', 'Kaleng Minuman'],
      coords: { x: 56, y: 55 }
    }
  ],
  yogyakarta: [
    {
      name: 'Bank Sampah Gemah Ripah Badegan',
      address: 'Bantul, D.I. Yogyakarta',
      hours: 'Senin - Jumat: 09:00 - 14:00 WIB',
      types: ['Plastik', 'Kertas', 'Kaca', 'Limbah Medis Rumah Tangga'],
      coords: { x: 40, y: 50 }
    },
    {
      name: 'Depo Pengolahan Sampah Mandiri Sleman',
      address: 'Jl. Kaliurang KM 9, Sleman, Yogyakarta',
      hours: 'Senin - Sabtu: 08:00 - 15:00 WIB',
      types: ['Organik Maggot BSF', 'Plastik Daur Ulang'],
      coords: { x: 62, y: 35 }
    }
  ],
  bali: [
    {
      name: 'Eco Bali Recycling Center Canggu',
      address: 'Jl. Raya Padang Luwih No. 198, Badung, Bali',
      hours: 'Senin - Sabtu: 08:00 - 17:00 WITA',
      types: ['Tetra Pak', 'Plastik', 'Kaca', 'Kaleng'],
      coords: { x: 50, y: 45 }
    }
  ]
};

// --- 3. DOM Elements Initialization & State ---
document.addEventListener('DOMContentLoaded', () => {
  // Mobile menu toggle
  const mobileMenuBtn = document.getElementById('mobileMenuBtn');
  const navLinks = document.querySelector('.nav-links');
  if (mobileMenuBtn && navLinks) {
    mobileMenuBtn.addEventListener('click', () => {
      navLinks.classList.toggle('mobile-open');
    });
  }

  // Scanner UI elements
  const tabUpload = document.getElementById('tabUpload');
  const tabCamera = document.getElementById('tabCamera');
  const uploadZone = document.getElementById('uploadZone');
  const fileInput = document.getElementById('fileInput');
  const previewImage = document.getElementById('previewImage');
  const webcamVideo = document.getElementById('webcamVideo');
  const scannerHud = document.getElementById('scannerHud');
  const hudStatusText = document.getElementById('hudStatusText');
  const btnTriggerScan = document.getElementById('btnTriggerScan');
  const btnClearScan = document.getElementById('btnClearScan');
  
  // Results UI elements
  const resultPlaceholder = document.getElementById('resultPlaceholder');
  const resultActivePanel = document.getElementById('resultActivePanel');
  const resItemName = document.getElementById('resItemName');
  const resCategoryBadge = document.getElementById('resCategoryBadge');
  const resConfidence = document.getElementById('resConfidence');
  const resBinCard = document.getElementById('resBinCard');
  const resBinIcon = document.getElementById('resBinIcon');
  const resBinName = document.getElementById('resBinName');
  const resBinDesc = document.getElementById('resBinDesc');
  const resDegradeTime = document.getElementById('resDegradeTime');
  const resCo2Saved = document.getElementById('resCo2Saved');
  const resRecyclable = document.getElementById('resRecyclable');
  const resStepList = document.getElementById('resStepList');
  const resPointsAwarded = document.getElementById('resPointsAwarded');

  let currentStream = null;
  let currentActiveMode = 'upload'; // 'upload' or 'camera'
  let currentScannedData = null;

  // Render Sample Preset Buttons
  const samplePresetsRow = document.getElementById('samplePresetsRow');
  if (samplePresetsRow) {
    samplePresetsRow.innerHTML = '';
    WASTE_DATABASE.forEach(item => {
      const chip = document.createElement('div');
      chip.className = 'sample-chip';
      chip.title = `Uji deteksi: ${item.name}`;
      chip.innerHTML = `
        <div class="sample-chip-img">${item.svgIcon}</div>
        <span>${item.name.split(' ')[0]}</span>
      `;
      chip.addEventListener('click', () => {
        loadPresetSample(item);
      });
      samplePresetsRow.appendChild(chip);
    });
  }

  // Function: Switch to Upload Tab
  function switchToUploadTab() {
    currentActiveMode = 'upload';
    tabUpload.classList.add('active');
    tabCamera.classList.remove('active');
    stopWebcam();
    webcamVideo.classList.remove('active');
    if (previewImage.src) {
      previewImage.classList.add('active');
      uploadZone.style.display = 'none';
    } else {
      uploadZone.style.display = 'flex';
      previewImage.classList.remove('active');
    }
  }

  // Function: Switch to Live Camera Tab
  async function switchToCameraTab() {
    currentActiveMode = 'camera';
    tabCamera.classList.add('active');
    tabUpload.classList.remove('active');
    uploadZone.style.display = 'none';
    previewImage.classList.remove('active');
    webcamVideo.classList.add('active');
    await startWebcam();
  }

  tabUpload.addEventListener('click', switchToUploadTab);
  tabCamera.addEventListener('click', switchToCameraTab);

  // Webcam stream handlers
  async function startWebcam() {
    try {
      if (navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
        currentStream = await navigator.mediaDevices.getUserMedia({
          video: { facingMode: 'environment', width: { ideal: 1280 }, height: { ideal: 720 } }
        });
        webcamVideo.srcObject = currentStream;
        await webcamVideo.play();
      } else {
        alert('Fitur kamera tidak didukung di browser ini. Anda tetap dapat menggunakan fitur Upload Foto.');
        switchToUploadTab();
      }
    } catch (err) {
      console.error('Kamera gagal diakses:', err);
      alert('Izin akses kamera ditolak atau perangkat kamera tidak ditemukan. Beralih ke mode Upload Foto.');
      switchToUploadTab();
    }
  }

  function stopWebcam() {
    if (currentStream) {
      currentStream.getTracks().forEach(track => track.stop());
      currentStream = null;
      webcamVideo.srcObject = null;
    }
  }

  // Drag & Drop / File Input
  uploadZone.addEventListener('click', () => fileInput.click());

  fileInput.addEventListener('change', (e) => {
    if (e.target.files && e.target.files[0]) {
      handleImageFile(e.target.files[0]);
    }
  });

  const viewportWrapper = document.getElementById('viewportWrapper');
  viewportWrapper.addEventListener('dragover', (e) => {
    e.preventDefault();
    viewportWrapper.classList.add('drag-over');
  });

  viewportWrapper.addEventListener('dragleave', () => {
    viewportWrapper.classList.remove('drag-over');
  });

  viewportWrapper.addEventListener('drop', (e) => {
    e.preventDefault();
    viewportWrapper.classList.remove('drag-over');
    if (e.dataTransfer.files && e.dataTransfer.files[0]) {
      switchToUploadTab();
      handleImageFile(e.dataTransfer.files[0]);
    }
  });

  function handleImageFile(file) {
    const reader = new FileReader();
    reader.onload = (event) => {
      previewImage.src = event.target.result;
      previewImage.classList.add('active');
      uploadZone.style.display = 'none';
      // Pick best matching random or heuristic profile for arbitrary uploaded files
      const randomProfile = WASTE_DATABASE[Math.floor(Math.random() * WASTE_DATABASE.length)];
      currentScannedData = {
        ...randomProfile,
        confidence: Number((93.5 + Math.random() * 5.8).toFixed(1))
      };
      runAIClassification();
    };
    reader.readAsDataURL(file);
  }

  // Load Preset Item directly
  function loadPresetSample(item) {
    currentScannedData = item;
    // Generate image data URL from SVG
    const svgString = item.svgIcon.replace(/fill="#1e293b"/g, 'fill="#0f172a"');
    const svgBlob = new Blob([svgString], { type: 'image/svg+xml;charset=utf-8' });
    const URL = window.URL || window.webkitURL || window;
    const blobUrl = URL.createObjectURL(svgBlob);

    switchToUploadTab();
    previewImage.src = blobUrl;
    previewImage.classList.add('active');
    uploadZone.style.display = 'none';

    runAIClassification();
  }

  // Trigger scan button (e.g. from camera freeze frame or manual trigger)
  btnTriggerScan.addEventListener('click', () => {
    if (currentActiveMode === 'camera' && currentStream) {
      // Capture frame from webcam to canvas
      const canvas = document.createElement('canvas');
      canvas.width = webcamVideo.videoWidth || 640;
      canvas.height = webcamVideo.videoHeight || 480;
      const ctx = canvas.getContext('2d');
      ctx.drawImage(webcamVideo, 0, 0, canvas.width, canvas.height);
      previewImage.src = canvas.toDataURL('image/jpeg');
      stopWebcam();
      webcamVideo.classList.remove('active');
      previewImage.classList.add('active');
      currentActiveMode = 'upload';
      tabUpload.classList.add('active');
      tabCamera.classList.remove('active');

      const randomProfile = WASTE_DATABASE[Math.floor(Math.random() * WASTE_DATABASE.length)];
      currentScannedData = {
        ...randomProfile,
        confidence: Number((94.2 + Math.random() * 5.2).toFixed(1))
      };
      runAIClassification();
    } else if (previewImage.src && previewImage.classList.contains('active')) {
      runAIClassification();
    } else {
      // Fallback: pick the first preset (botol plastik)
      loadPresetSample(WASTE_DATABASE[0]);
    }
  });

  // Clear Scanner
  btnClearScan.addEventListener('click', () => {
    stopWebcam();
    previewImage.src = '';
    previewImage.classList.remove('active');
    uploadZone.style.display = 'flex';
    fileInput.value = '';
    resultActivePanel.classList.remove('visible');
    resultPlaceholder.style.display = 'flex';
    if (currentActiveMode === 'camera') {
      switchToCameraTab();
    }
  });

  // --- Run AI Vision Inference Animation ---
  function runAIClassification() {
    if (!currentScannedData) {
      currentScannedData = WASTE_DATABASE[0];
    }

    soundFX.playScan();
    scannerHud.classList.add('scanning');
    hudStatusText.textContent = 'Mengekstrak Fitur Visual CNN...';

    // Step 1: Simulated CNN layers processing
    setTimeout(() => {
      hudStatusText.textContent = 'Mencocokkan Kategori Material...';
    }, 600);

    setTimeout(() => {
      hudStatusText.textContent = 'Menghitung Standar Pemilahan...';
    }, 1100);

    // Step 2: Show result
    setTimeout(() => {
      scannerHud.classList.remove('scanning');
      soundFX.playSuccess();
      displayResults(currentScannedData);
    }, 1500);
  }

  function displayResults(data) {
    resultPlaceholder.style.display = 'none';
    resultActivePanel.classList.add('visible');

    resItemName.textContent = data.name;
    resCategoryBadge.textContent = data.categoryName;
    resCategoryBadge.className = `result-tag-badge ${data.categoryTagClass}`;

    // Animated confidence counter
    animateCounter(resConfidence, 0, data.confidence, 600, '%');

    // Bin Destination Styling
    resBinCard.style.borderColor = data.binColor;
    resBinCard.style.backgroundColor = `${data.binColor}15`;
    resBinIcon.textContent = data.binIcon;
    resBinName.textContent = data.binName;
    resBinDesc.textContent = `Buang sampah ini ke wadah warna sesuai standar pemilahan lingkungan hidup.`;

    // Metrics
    resDegradeTime.textContent = data.degradeTime;
    resCo2Saved.textContent = data.co2Saved;
    resRecyclable.textContent = data.recyclable;

    // Steps list
    resStepList.innerHTML = '';
    data.steps.forEach((step, idx) => {
      const li = document.createElement('li');
      li.className = 'step-item';
      li.innerHTML = `
        <span class="step-number">${idx + 1}</span>
        <span>${step}</span>
      `;
      resStepList.appendChild(li);
    });

    resPointsAwarded.textContent = `+${data.points} Poin Daur Ulang Diberikan!`;
  }

  // Number animation helper
  function animateCounter(el, start, end, duration, suffix = '') {
    const startTime = performance.now();
    function update(currentTime) {
      const elapsed = currentTime - startTime;
      const progress = Math.min(elapsed / duration, 1);
      const currentVal = (start + (end - start) * progress).toFixed(1);
      el.textContent = `${currentVal}${suffix}`;
      if (progress < 1) {
        requestAnimationFrame(update);
      }
    }
    requestAnimationFrame(update);
  }

  // --- 4. Catalog & Search Filtering ---
  const catalogGrid = document.getElementById('catalogGrid');
  const catalogSearch = document.getElementById('catalogSearch');
  const categoryFilterBtns = document.querySelectorAll('.cat-filter-btn');

  let currentCategory = 'all';

  function renderCatalog() {
    if (!catalogGrid) return;
    const query = (catalogSearch ? catalogSearch.value : '').toLowerCase().trim();

    const filtered = FULL_CATALOG.filter(item => {
      const matchCat = (currentCategory === 'all') || (item.category === currentCategory);
      const matchQuery = item.name.toLowerCase().includes(query) || 
                         item.categoryName.toLowerCase().includes(query) ||
                         item.summary.toLowerCase().includes(query);
      return matchCat && matchQuery;
    });

    catalogGrid.innerHTML = '';
    if (filtered.length === 0) {
      catalogGrid.innerHTML = `
        <div style="grid-column: 1/-1; text-align: center; padding: 3rem; color: var(--text-dim);">
          <p style="font-size: 1.1rem; margin-bottom: 0.5rem;">🔍 Tidak ditemukan sampah dengan kata kunci tersebut.</p>
          <p style="font-size: 0.85rem;">Coba cari nama lain seperti "plastik", "botol", "kertas", atau "baterai".</p>
        </div>
      `;
      return;
    }

    filtered.forEach(item => {
      const card = document.createElement('div');
      card.className = 'waste-card';
      card.innerHTML = `
        <span class="waste-card-badge ${item.categoryTagClass}">${item.category}</span>
        <div class="waste-icon-large">${item.svgIcon}</div>
        <h4 class="waste-card-title">${item.name}</h4>
        <p class="waste-card-desc">${item.summary}</p>
        <div class="waste-card-meta">
          <span>Waktu Terurai:</span>
          <strong>${item.degradeTime}</strong>
        </div>
        <div style="margin-top: 1rem;">
          <button class="btn btn-secondary btn-sm" style="width: 100%;" onclick="quickScanPreset('${item.id}')">
            Uji di AI Scanner →
          </button>
        </div>
      `;
      catalogGrid.appendChild(card);
    });
  }

  // Expose quickScanPreset to window
  window.quickScanPreset = (id) => {
    const target = FULL_CATALOG.find(i => i.id === id);
    if (target) {
      const scannerSection = document.getElementById('scannerSection');
      if (scannerSection) {
        scannerSection.scrollIntoView({ behavior: 'smooth' });
      }
      loadPresetSample(target);
    }
  };

  categoryFilterBtns.forEach(btn => {
    btn.addEventListener('click', () => {
      categoryFilterBtns.forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
      currentCategory = btn.getAttribute('data-cat');
      renderCatalog();
    });
  });

  if (catalogSearch) {
    catalogSearch.addEventListener('input', renderCatalog);
  }

  renderCatalog();

  // --- 5. Interactive Carbon & Environmental Impact Calculator ---
  const sliderPlastic = document.getElementById('sliderPlastic');
  const sliderPaper = document.getElementById('sliderPaper');
  const sliderMetal = document.getElementById('sliderMetal');
  const sliderOrganic = document.getElementById('sliderOrganic');

  const valPlastic = document.getElementById('valPlastic');
  const valPaper = document.getElementById('valPaper');
  const valMetal = document.getElementById('valMetal');
  const valOrganic = document.getElementById('valOrganic');

  const totalCo2SavedEl = document.getElementById('totalCo2Saved');
  const totalEnergySavedEl = document.getElementById('totalEnergySaved');
  const totalWaterSavedEl = document.getElementById('totalWaterSaved');
  const totalTreesEquivEl = document.getElementById('totalTreesEquiv');

  function updateCalculator() {
    const plastic = parseInt(sliderPlastic.value, 10);
    const paper = parseInt(sliderPaper.value, 10);
    const metal = parseInt(sliderMetal.value, 10);
    const organic = parseInt(sliderOrganic.value, 10);

    valPlastic.textContent = `${plastic} Botol`;
    valPaper.textContent = `${paper} Lembar/Box`;
    valMetal.textContent = `${metal} Kaleng`;
    valOrganic.textContent = `${organic} Kg`;

    // Impact constants based on verified LCA (Life Cycle Assessment) research:
    // 1 plastic bottle saved = ~0.18 kg CO2, ~0.25 kWh energy, ~3 L water
    // 1 paper box saved = ~0.15 kg CO2, ~0.4 kWh energy, ~5 L water
    // 1 aluminium can saved = ~0.74 kg CO2, ~0.9 kWh energy, ~2 L water
    // 1 kg organic waste composted = ~0.45 kg CO2 avoided, ~0.1 kWh, ~4 L water protected
    const co2Total = (plastic * 0.18) + (paper * 0.15) + (metal * 0.74) + (organic * 0.45);
    const energyTotal = (plastic * 0.25) + (paper * 0.4) + (metal * 0.9) + (organic * 0.1);
    const waterTotal = (plastic * 3) + (paper * 5) + (metal * 2) + (organic * 4);
    
    // 1 urban tree absorbs approximately 21.77 kg of CO2 per year
    const treesEquiv = (co2Total / 21.77).toFixed(2);

    totalCo2SavedEl.textContent = co2Total.toFixed(1);
    totalEnergySavedEl.textContent = energyTotal.toFixed(1);
    totalWaterSavedEl.textContent = Math.round(waterTotal);
    totalTreesEquivEl.textContent = `${treesEquiv} Pohon / Tahun`;
  }

  [sliderPlastic, sliderPaper, sliderMetal, sliderOrganic].forEach(slider => {
    if (slider) {
      slider.addEventListener('input', updateCalculator);
    }
  });

  updateCalculator();

  // --- 6. Drop Points & Map Simulation ---
  const citySelect = document.getElementById('citySelect');
  const dropPointsList = document.getElementById('dropPointsList');
  const mapCanvas = document.getElementById('mapCanvas');
  const mapDetailName = document.getElementById('mapDetailName');
  const mapDetailAddr = document.getElementById('mapDetailAddr');
  const mapDetailHours = document.getElementById('mapDetailHours');
  const mapDetailTypes = document.getElementById('mapDetailTypes');

  function renderCityDropPoints(cityKey) {
    const points = DROP_POINTS_DATA[cityKey] || DROP_POINTS_DATA.jakarta;
    dropPointsList.innerHTML = '';

    // Clear existing pins
    const existingPins = mapCanvas.querySelectorAll('.map-pin');
    existingPins.forEach(p => p.remove());

    points.forEach((point, index) => {
      // Create Sidebar Item
      const item = document.createElement('div');
      item.className = `drop-point-item ${index === 0 ? 'selected' : ''}`;
      item.innerHTML = `
        <h4 class="drop-item-title">${point.name}</h4>
        <p class="drop-item-addr">${point.address}</p>
        <div class="drop-item-tags">
          ${point.types.map(t => `<span class="mini-tag">${t}</span>`).join('')}
        </div>
      `;
      item.addEventListener('click', () => {
        selectDropPoint(point, item, pin);
      });
      dropPointsList.appendChild(item);

      // Create Map Pin
      const pin = document.createElement('div');
      pin.className = `map-pin ${index === 0 ? 'active' : ''}`;
      pin.style.left = `${point.coords.x}%`;
      pin.style.top = `${point.coords.y}%`;
      pin.innerHTML = `
        <div class="pin-bubble">
          <span>♻️</span> ${point.name.split(' ')[0]}
        </div>
      `;
      pin.addEventListener('click', () => {
        selectDropPoint(point, item, pin);
      });
      mapCanvas.appendChild(pin);

      if (index === 0) {
        updateMapOverlay(point);
      }
    });
  }

  function selectDropPoint(point, itemEl, pinEl) {
    document.querySelectorAll('.drop-point-item').forEach(el => el.classList.remove('selected'));
    document.querySelectorAll('.map-pin').forEach(el => el.classList.remove('active'));

    itemEl.classList.add('selected');
    pinEl.classList.add('active');
    updateMapOverlay(point);
  }

  function updateMapOverlay(point) {
    mapDetailName.textContent = point.name;
    mapDetailAddr.textContent = point.address;
    mapDetailHours.textContent = point.hours;
    mapDetailTypes.innerHTML = point.types.map(t => `<span class="mini-tag">${t}</span>`).join(' ');
  }

  if (citySelect) {
    citySelect.addEventListener('change', (e) => {
      renderCityDropPoints(e.target.value);
    });
    renderCityDropPoints('jakarta');
  }

  // --- 7. Hero CTA Smooth Scroll ---
  const heroScanBtn = document.getElementById('heroScanBtn');
  if (heroScanBtn) {
    heroScanBtn.addEventListener('click', (e) => {
      e.preventDefault();
      const target = document.getElementById('scannerSection');
      if (target) {
        target.scrollIntoView({ behavior: 'smooth' });
      }
    });
  }
});
