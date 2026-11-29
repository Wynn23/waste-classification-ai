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

const CLASSES_DATA = [
  {
    name: 'battery',
    indoName: 'Baterai & Limbah B3',
    degradation: '100+ tahun',
    examples: 'Baterai AA/AAA, aki bekas, baterai litium HP dan laptop',
    advice: 'Limbah B3 berbahaya, jangan dibuang ke tempat sampah umum. Serahkan ke drop-box e-waste.'
  },
  {
    name: 'biological',
    indoName: 'Organik & Sisa Makanan',
    degradation: '2–4 minggu',
    examples: 'Sisa sayur, kulit buah, sisa nasi, daun gugur',
    advice: 'Tiriskan kuah dan pisahkan dari plastik. Cocok diolah menjadi kompos atau eco-enzyme.'
  },
  {
    name: 'brown-glass',
    indoName: 'Kaca Cokelat',
    degradation: '1 juta+ tahun',
    examples: 'Botol sirup obat, botol minuman herbal, botol kecap',
    advice: 'Bilas sisa cairan dan lepas tutup botol. Kaca cokelat bisa didaur ulang tanpa batas.'
  },
  {
    name: 'cardboard',
    indoName: 'Kardus & Karton',
    degradation: '2–5 bulan',
    examples: 'Kardus belanja online, karton kemasan makanan, duplex',
    advice: 'Lepas lakban dan lipat rata agar menghemat ruang penyimpanan.'
  },
  {
    name: 'clothes',
    indoName: 'Pakaian & Tekstil',
    degradation: '20–200 tahun',
    examples: 'Baju bekas, jeans rusak, kain sprei, serbet',
    advice: 'Donasikan bila masih layak. Kain perca bisa jadi bahan isian atau lap.'
  },
  {
    name: 'green-glass',
    indoName: 'Kaca Hijau',
    degradation: '1 juta+ tahun',
    examples: 'Botol soda hijau, botol minyak zaitun, toples hijau',
    advice: 'Bilas bersih sisa minuman. Kaca hijau dilebur bersama kelompok warna sejenis.'
  },
  {
    name: 'metal',
    indoName: 'Kaleng & Logam',
    degradation: '50–500 tahun',
    examples: 'Kaleng soda aluminium, kaleng biskuit, tutup botol logam',
    advice: 'Aluminium bisa dilebur berulang tanpa batas dan menghemat energi hingga 95%.'
  },
  {
    name: 'paper',
    indoName: 'Kertas & Majalah',
    degradation: '2–6 minggu',
    examples: 'Kertas HVS, dokumen kantor, koran, buku bekas',
    advice: 'Jaga tetap kering, jangan terkena minyak, dan ikat rapi saat disetor.'
  },
  {
    name: 'plastic',
    indoName: 'Plastik Kemasan',
    degradation: '20–450 tahun',
    examples: 'Botol air PET, gelas plastik, kantong kresek, sachet',
    advice: 'Kosongkan sisa cairan, bilas, lalu pipihkan sebelum disetor ke bank sampah.'
  },
  {
    name: 'shoes',
    indoName: 'Sepatu & Alas Kaki',
    degradation: '30–40 tahun',
    examples: 'Sepatu kets lama, sandal jepit, sepatu kulit bekas',
    advice: 'Ikat sepasang agar tidak terpisah. Sol karet bisa didaur ulang menjadi lantai lapangan.'
  },
  {
    name: 'trash',
    indoName: 'Residu & Campuran',
    degradation: 'bervariasi',
    examples: 'Tisu basah kotor, puntung rokok, styrofoam, sachet multilayer',
    advice: 'Bungkus rapat sebelum dibuang ke penampungan sampah residu.'
  },
  {
    name: 'white-glass',
    indoName: 'Kaca Bening',
    degradation: '1 juta+ tahun',
    examples: 'Botol sirup bening, toples selai, piring kaca bening',
    advice: 'Bilas noda makanan atau minyak. Kaca bening punya nilai jual daur ulang tertinggi.'
  }
];

export default function ClassGuide() {
  return (
    <section>
      <header className="mb-6 max-w-2xl">
        <h2 className="text-h2 font-extrabold">Indeks material</h2>
        <p className="mt-2 text-base text-ink-soft">
          Dua belas kategori yang dikenali model. Setiap kartu memuat contoh, waktu terurai, dan cara memilah yang benar.
        </p>
      </header>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {CLASSES_DATA.map((item) => {
          const swatch = SWATCH[item.name] || '#5E6A66';
          return (
            <article
              key={item.name}
              className="flex flex-col border-2 border-ink bg-panel transition-colors hover:bg-signal/10"
            >
              <div className="h-2.5 border-b-2 border-ink" style={{ backgroundColor: swatch }} />
              <div className="flex flex-1 flex-col p-4">
                <div className="flex items-start justify-between gap-3">
                  <h3 className="text-base font-extrabold leading-tight">{item.indoName}</h3>
                  <span
                    className="mt-1 h-3 w-3 shrink-0 border-2 border-ink"
                    style={{ backgroundColor: swatch }}
                    aria-hidden="true"
                  />
                </div>
                <p className="mt-0.5 text-micro font-semibold text-ink-soft">Kelas model: {item.name}</p>

                <div className="mt-4 border-t-2 border-ink/15 pt-3">
                  <p className="text-micro font-bold text-ink-soft">Terurai dalam</p>
                  <p className="text-xl font-extrabold leading-tight">{item.degradation}</p>
                </div>

                <div className="mt-3">
                  <p className="text-micro font-bold text-ink-soft">Contoh</p>
                  <p className="text-small text-ink">{item.examples}</p>
                </div>

                <p className="mt-3 flex-1 border-t-2 border-ink/15 pt-3 text-small text-ink-soft">
                  {item.advice}
                </p>
              </div>
            </article>
          );
        })}
      </div>
    </section>
  );
}
