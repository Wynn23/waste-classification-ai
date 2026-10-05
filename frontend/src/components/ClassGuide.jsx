import React from 'react';

const CLASSES_DATA = [
  {
    name: 'Cardboard',
    indoName: 'Kardus & Karton Kemasan',
    icon: '📦',
    color: 'border-orange-500/40 bg-orange-950/20 text-orange-400',
    degradation: '2 - 5 Bulan',
    examples: 'Boks paket belanja online, karton bergelombang, duplex',
    advice: 'Lepas lakban isolasi dan lipat rata agar menghemat ruang.'
  },
  {
    name: 'Glass',
    indoName: 'Kaca & Botol Beling',
    icon: '🔷',
    color: 'border-cyan-500/40 bg-cyan-950/20 text-cyan-400',
    degradation: '1 Juta+ Tahun',
    examples: 'Botol sirup, toples kaca, pecahan piring beling',
    advice: 'Jika pecah, bungkus dengan kardus tebal demi keselamatan petugas.'
  },
  {
    name: 'Metal',
    indoName: 'Kaleng & Logam',
    icon: '🥫',
    color: 'border-slate-400/40 bg-slate-900/30 text-slate-300',
    degradation: '50 - 500 Tahun',
    examples: 'Kaleng minuman soda, kaleng biskuit/susu, tutup botol logam',
    advice: 'Aluminium dapat dilebur berulang kali tanpa batas (100% daur ulang).'
  },
  {
    name: 'Paper',
    indoName: 'Kertas & Majalah',
    icon: '🔵',
    color: 'border-blue-500/40 bg-blue-950/20 text-blue-400',
    degradation: '2 - 6 Minggu',
    examples: 'Kertas HVS, dokumen kantor, koran, buku bekas',
    advice: 'Jaga tetap kering, jangan basahi, dan ikat rapi saat disetor.'
  },
  {
    name: 'Plastic',
    indoName: 'Sampah Plastik (Anorganik)',
    icon: '🟡',
    color: 'border-amber-500/40 bg-amber-950/20 text-amber-400',
    degradation: '20 - 450 Tahun',
    examples: 'Botol air minum PET, gelas plastik, kantong kresek, kemasan sachet',
    advice: 'Kosongkan sisa cairan, bilas bersih, dan pipihkan untuk bank sampah.'
  },
  {
    name: 'Trash',
    indoName: 'Sampah Residu / Campuran',
    icon: '🗑️',
    color: 'border-rose-500/40 bg-rose-950/20 text-rose-400',
    degradation: 'Bervariasi',
    examples: 'Tisu basah kotor, puntung rokok, styrofoam bekas, kemasan laminasi',
    advice: 'Bungkus rapat sebelum dibuang ke wadah residu akhir.'
  }
];

export default function ClassGuide({ onSelectClass }) {
  return (
    <div className="bg-forest-card/90 border border-forest-border rounded-2xl p-6 sm:p-8 backdrop-blur-xl shadow-2xl space-y-6">
      <div className="text-center max-w-2xl mx-auto mb-6">
        <h3 className="text-2xl sm:text-3xl font-bold text-white tracking-tight">
          6 Kategori Klasifikasi Sampah
        </h3>
        <p className="text-slate-400 text-sm mt-1.5">
          Model TensorFlow dilatih untuk mengenali enam kategori utama sampah berikut sesuai standar pemilahan lingkungan.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {CLASSES_DATA.map((item) => (
          <div
            key={item.name}
            className={`p-5 rounded-xl border transition-all hover:scale-[1.02] ${item.color}`}
          >
            <div className="flex items-center space-x-3 mb-3">
              <span className="text-3xl">{item.icon}</span>
              <div>
                <h4 className="text-base font-bold text-white">{item.name}</h4>
                <span className="text-xs font-medium text-slate-400">{item.indoName}</span>
              </div>
            </div>

            <div className="space-y-2 text-xs text-slate-300">
              <div>
                <span className="text-slate-400 font-semibold block">Contoh:</span>
                <span className="text-slate-200">{item.examples}</span>
              </div>
              <div>
                <span className="text-slate-400 font-semibold block">Waktu Terurai:</span>
                <span className="font-mono text-eco-300 font-bold">{item.degradation}</span>
              </div>
              <div className="pt-2 border-t border-forest-border/40">
                <span className="text-slate-400 font-semibold block">Tips Pemilahan:</span>
                <span className="text-slate-300 italic">{item.advice}</span>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
