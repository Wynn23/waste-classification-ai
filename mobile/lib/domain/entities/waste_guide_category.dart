import 'package:flutter/material.dart';

class WasteGuideCategory {
  final String id;
  final String name;
  final String indoName;
  final String binColorName;
  final Color binColor;
  final String icon;
  final String decomposition;
  final String description;
  final String typeGroup; // 'Semua', 'Daur Ulang', 'Organik', 'B3 & Khusus', 'Residu'
  final List<String> examples;
  final List<String> tips;

  WasteGuideCategory({
    required this.id,
    required this.name,
    required this.indoName,
    required this.binColorName,
    required this.binColor,
    required this.icon,
    required this.decomposition,
    required this.description,
    required this.typeGroup,
    required this.examples,
    required this.tips,
  });

  /// Daftar lengkap 12 Kategori Sampah yang selaras dengan model Vision AI
  static List<WasteGuideCategory> getCategories() {
    return [
      WasteGuideCategory(
        id: 'battery',
        name: 'Battery',
        indoName: 'Baterai & Limbah B3',
        binColorName: 'Tempat Sampah Merah (Limbah B3)',
        binColor: const Color(0xFFB93B25),
        icon: '🔋',
        decomposition: '100+ tahun (Mengandung logam berat)',
        description: 'Limbah bahan berbahaya dan beracun (B3) yang mengandung asam sulfat, timbal, merkuri, dan kadmium yang dapat mencemari tanah serta air tanah.',
        typeGroup: 'B3 & Khusus',
        examples: ['Baterai AA/AAA', 'Baterai HP/Laptop', 'Aki motor/mobil', 'Baterai jam kancing', 'Powerbank rusak'],
        tips: [
          'Jangan membuang ke tempat sampah umum bersama sampah rumah tangga.',
          'Tutup kutub baterai dengan selotip agar tidak memicu gesekan atau korsleting/api.',
          'Kumpulkan secara terpisah dan serahkan ke dropbox e-waste atau bank sampah limbah B3.',
        ],
      ),
      WasteGuideCategory(
        id: 'biological',
        name: 'Biological',
        indoName: 'Organik & Sisa Makanan',
        binColorName: 'Tempat Sampah Hijau (Organik)',
        binColor: const Color(0xFF2E7D4F),
        icon: '🍏',
        decomposition: '2 minggu - 6 bulan',
        description: 'Limbah organik basah dari sisa makhluk hidup yang dapat terurai secara hayati oleh mikroorganisme pengurai tanah.',
        typeGroup: 'Organik',
        examples: ['Sisa sayur & buah', 'Sisa nasi & lauk', 'Kulit telur', 'Dedaunan kering', 'Ampas kopi & teh'],
        tips: [
          'Tiriskan sisa kuah atau minyak berlebih agar tidak menimbulkan bau asam busuk.',
          'Pisahkan dari plastik pembungkus, staples kantong teh, atau kawat karet.',
          'Sangat baik diolah menjadi pupuk kompos biopori, pakan maggot BSF, atau cairan Eco-Enzyme.',
        ],
      ),
      WasteGuideCategory(
        id: 'brown-glass',
        name: 'Brown Glass',
        indoName: 'Kaca Cokelat (Amber Glass)',
        binColorName: 'Tempat Sampah Kaca Cokelat',
        binColor: const Color(0xFF6B4423),
        icon: '🍾',
        decomposition: '1.000.000+ tahun (Tidak terurai)',
        description: 'Kaca berwarna gelap yang dirancang untuk melindungi cairan sensitif cahaya dari radiasi sinar ultraviolet matahari.',
        typeGroup: 'Daur Ulang',
        examples: ['Botol sirup obat/farmasi', 'Botol kecap/saus amber', 'Botol suplemen herbal', 'Toples kaca cokelat'],
        tips: [
          'Bilas bersih sisa isi cairan dan lepaskan tutup plastik atau aluminium.',
          'Kaca cokelat dilebur bersama kelompok kaca warna sejenis untuk mempertahankan mutu.',
          'Dapat dilebur dan didaur ulang 100% tanpa penurunan kualitas.',
        ],
      ),
      WasteGuideCategory(
        id: 'cardboard',
        name: 'Cardboard',
        indoName: 'Kardus & Karton Box',
        binColorName: 'Tempat Sampah Cokelat / Biru',
        binColor: const Color(0xFFB4701E),
        icon: '📦',
        decomposition: '2 - 5 bulan',
        description: 'Bahan kemasan bergelombang (corrugated) berbahan serat selulosa tebal yang memiliki nilai ekonomis tinggi dalam industri pulp daur ulang.',
        typeGroup: 'Daur Ulang',
        examples: ['Kardus belanja online', 'Karton makanan/sereal', 'Box sepatu', 'Karton duplex'],
        tips: [
          'Lepaskan selotip bening, lakban cokelat, dan label pengiriman plastik.',
          'Lipat rata (flatten) kardus untuk menghemat ruang penyimpanan dan angkut.',
          'Jaga agar tetap kering dan jangan sampai terkena minyak goreng atau kuah makanan.',
        ],
      ),
      WasteGuideCategory(
        id: 'clothes',
        name: 'Clothes',
        indoName: 'Pakaian & Tekstil Bekas',
        binColorName: 'Drop-box Tekstil / Pink',
        binColor: const Color(0xFFA83E6B),
        icon: '👕',
        decomposition: '20 - 200 tahun (Bahan sintetis/poliester)',
        description: 'Limbah kain serat alami (katun, wol) maupun sintetis (poliester, nilon, spandeks) yang membutuhkan penanganan khusus agar tidak menumpuk di TPA.',
        typeGroup: 'B3 & Khusus',
        examples: ['Baju bekas', 'Celana jeans rusak', 'Kain sprei', 'Handuk bekas', 'Sisa kain perca'],
        tips: [
          'Bila masih layak pakai, utamakan untuk didonasikan ke yayasan sosial.',
          'Kain rusak dapat dialihfungsikan menjadi kain lap perca pembersih rumah tangga.',
          'Industri daur ulang tekstil dapat memintal kembali serat kain menjadi bahan isolasi atau karpet.',
        ],
      ),
      WasteGuideCategory(
        id: 'green-glass',
        name: 'Green Glass',
        indoName: 'Kaca Hijau (Green Glass)',
        binColorName: 'Tempat Sampah Kaca Hijau',
        binColor: const Color(0xFF3B7A3B),
        icon: '🟢',
        decomposition: '1.000.000+ tahun (Abadi)',
        description: 'Botol dan kemasan kaca dengan pewarna hijau (biasanya mengandung oksida besi atau kromium) yang sering dipakai untuk minuman soda atau minyak.',
        typeGroup: 'Daur Ulang',
        examples: ['Botol minuman bersoda hijau', 'Botol minyak zaitun', 'Toples kaca hijau', 'Pecahan kaca hijau'],
        tips: [
          'Kosongkan dan bilas sisa minuman dengan air bersih.',
          'Jika kaca pecah, bungkus rapat dengan kardus tebal demi keselamatan petugas pengangkut sampah.',
          'Kaca hijau dapat dilebur berulang kali menjadi botol baru.',
        ],
      ),
      WasteGuideCategory(
        id: 'metal',
        name: 'Metal',
        indoName: 'Kaleng & Logam',
        binColorName: 'Tempat Sampah Abu-abu (Logam)',
        binColor: const Color(0xFF5E6A66),
        icon: '🥫',
        decomposition: '50 - 500 tahun',
        description: 'Material aluminium, baja tipis, atau besi yang bernilai jual tinggi dan sangat ramah energi jika didaur ulang dibanding memproses bijih logam baru.',
        typeGroup: 'Daur Ulang',
        examples: ['Kaleng soda aluminium', 'Kaleng biskuit/susu kental manis', 'Tutup botol mahkota logam', 'Panci bekas rusak'],
        tips: [
          'Bilas kaleng dari sisa cairan manis untuk mencegah semut dan lalat.',
          'Injak atau pipihkan kaleng minuman aluminium agar kapasitas tempat sampah maksimal.',
          'Daur ulang aluminium menghemat hingga 95% energi dibanding penambangan bauksit baru.',
        ],
      ),
      WasteGuideCategory(
        id: 'paper',
        name: 'Paper',
        indoName: 'Kertas & Dokumen',
        binColorName: 'Tempat Sampah Biru (Kertas)',
        binColor: const Color(0xFF2F6FB0),
        icon: '📄',
        decomposition: '2 - 6 minggu',
        description: 'Limbah lembaran serat selulosa tanpa lapisan plastik yang siap dilebur kembali menjadi kertas koran, buku catatan, atau tisu daur ulang.',
        typeGroup: 'Daur Ulang',
        examples: ['Kertas HVS/kantor', 'Koran bekas', 'Buku tulis usang', 'Majalah', 'Brosur'],
        tips: [
          'Simpan di tempat kering dan jangan terkena air atau noda minyak.',
          'Gunakan kedua sisi kertas untuk mencatat sebelum memutuskan membuang.',
          'Ikat tumpukan kertas secara rapi dengan tali rami saat disetorkan ke bank sampah.',
        ],
      ),
      WasteGuideCategory(
        id: 'plastic',
        name: 'Plastic',
        indoName: 'Plastik Kemasan',
        binColorName: 'Tempat Sampah Kuning (Plastik)',
        binColor: const Color(0xFFC98A00),
        icon: '🟡',
        decomposition: '20 - 450 tahun',
        description: 'Kemasan anorganik polimer (PET, HDPE, LDPE, PP) yang membutuhkan waktu ratusan tahun untuk terurai dan dapat terfragmentasi menjadi mikroplastik.',
        typeGroup: 'Daur Ulang',
        examples: ['Botol air mineral (PET #1)', 'Gelas kopi cup plastik', 'Kantong kresek belanja', 'Kemasan sabun botol'],
        tips: [
          'Buka tutup botol dan pisahkan cincin penutup serta label pembungkusnya.',
          'Bilas sisa minuman dan remas botol hingga pipih sebelum dibuang.',
          'Utamakan membawa botol minum (tumbler) dan tas belanja kain untuk menekan timbulan plastik.',
        ],
      ),
      WasteGuideCategory(
        id: 'shoes',
        name: 'Shoes',
        indoName: 'Sepatu & Alas Kaki',
        binColorName: 'Wadah Alas Kaki Bekas',
        binColor: const Color(0xFF6B4FA0),
        icon: '👟',
        decomposition: '30 - 40 tahun (Sol karet & busa EVA)',
        description: 'Limbah alas kaki yang terdiri atas kombinasi sol karet sintetis, busa EVA, kulit sintetis, dan lem industri yang sulit terurai alami.',
        typeGroup: 'B3 & Khusus',
        examples: ['Sepatu sneakers lama', 'Sandal jepit karet', 'Sepatu pantofel rusak', 'Sepatu olahraga usang'],
        tips: [
          'Ikat sepasang sepatu menggunakan tali sepatunya agar tidak terpisah.',
          'Jika masih layak digunakan, cuci bersih dan salurkan untuk donasi.',
          'Sol karet bekas dapat digiling menjadi remah karet untuk bantalan lintasan lari atau taman bermain.',
        ],
      ),
      WasteGuideCategory(
        id: 'trash',
        name: 'Trash',
        indoName: 'Sampah Residu / Campuran',
        binColorName: 'Tempat Sampah Merah / Abu-abu (Residu)',
        binColor: const Color(0xFF4A4F4C),
        icon: '🗑️',
        decomposition: 'Bervariasi (Sangat sulit didaur ulang)',
        description: 'Sampah akhir yang tidak dapat didaur ulang dan tidak dapat dikomposkan, ditujukan langsung ke Tempat Pemrosesan Akhir (TPA).',
        typeGroup: 'Residu',
        examples: ['Tisu kotor bekas makan/toilet', 'Puntung rokok', 'Styrofoam bekas makanan', 'Sachet bumbu multilayer', 'Pembalut/popok'],
        tips: [
          'Bungkus rapat dalam kantong sampah agar tidak berserakan dan tidak menimbulkan bau.',
          'Kurangi barang sekali pakai untuk meminimalkan beban penumpukan sampah residu di TPA.',
          'Pastikan tidak mencampurkan baterai atau limbah berbahaya ke wadah residu umum.',
        ],
      ),
      WasteGuideCategory(
        id: 'white-glass',
        name: 'White Glass',
        indoName: 'Kaca Bening (Clear Glass)',
        binColorName: 'Tempat Sampah Kaca Bening',
        binColor: const Color(0xFF1F7F7D),
        icon: '🔷',
        decomposition: '1.000.000+ tahun (Abadi)',
        description: 'Kaca transparan tanpa pewarna (flint glass) yang memiliki nilai ekonomi dan daur ulang paling tinggi dalam industri peleburan kaca.',
        typeGroup: 'Daur Ulang',
        examples: ['Botol sirup bening', 'Toples kaca selai/madu', 'Piring/gelas kaca bening', 'Botol parfum kaca bening'],
        tips: [
          'Bilas bersih dari sisa makanan atau minyak manis.',
          'Lepaskan tutup ulir logam atau segel plastik leher botol.',
          'Kaca bening dapat dilebur 100% menjadi botol baru berkualitas tinggi berulang kali.',
        ],
      ),
    ];
  }

  /// Warna tema aksen berdasarkan nama kelas (Mendukung 12 kelas baru & fallback kelas lama)
  static Color getColorForClass(String className) {
    final clean = className.toLowerCase().replaceAll('_', '-').replaceAll(' ', '-').trim();
    switch (clean) {
      case 'battery':
        return const Color(0xFFB93B25);
      case 'biological':
      case 'organic':
        return const Color(0xFF2E7D4F);
      case 'brown-glass':
        return const Color(0xFF6B4423);
      case 'cardboard':
        return const Color(0xFFB4701E);
      case 'clothes':
        return const Color(0xFFA83E6B);
      case 'green-glass':
        return const Color(0xFF3B7A3B);
      case 'metal':
        return const Color(0xFF5E6A66);
      case 'paper':
        return const Color(0xFF2F6FB0);
      case 'plastic':
        return const Color(0xFFC98A00);
      case 'shoes':
        return const Color(0xFF6B4FA0);
      case 'trash':
        return const Color(0xFF4A4F4C);
      case 'white-glass':
      case 'glass':
        return const Color(0xFF1F7F7D);
      default:
        return const Color(0xFF2E7D4F);
    }
  }

  /// Ikon representatif berdasarkan nama kelas
  static String getIconForClass(String className) {
    final clean = className.toLowerCase().replaceAll('_', '-').replaceAll(' ', '-').trim();
    switch (clean) {
      case 'battery':
        return '🔋';
      case 'biological':
      case 'organic':
        return '🍏';
      case 'brown-glass':
        return '🍾';
      case 'cardboard':
        return '📦';
      case 'clothes':
        return '👕';
      case 'green-glass':
        return '🟢';
      case 'metal':
        return '🥫';
      case 'paper':
        return '📄';
      case 'plastic':
        return '🟡';
      case 'shoes':
        return '👟';
      case 'trash':
        return '🗑️';
      case 'white-glass':
      case 'glass':
        return '🔷';
      default:
        return '♻️';
    }
  }

  /// Nama bahasa Indonesia yang rapi untuk ditampilkan di UI
  static String getIndoNameForClass(String className) {
    final clean = className.toLowerCase().replaceAll('_', '-').replaceAll(' ', '-').trim();
    switch (clean) {
      case 'battery':
        return 'Baterai & Limbah B3';
      case 'biological':
      case 'organic':
        return 'Sampah Organik / Biologis';
      case 'brown-glass':
        return 'Kaca Cokelat (Amber)';
      case 'cardboard':
        return 'Kardus & Karton';
      case 'clothes':
        return 'Pakaian & Tekstil';
      case 'green-glass':
        return 'Kaca Hijau';
      case 'metal':
        return 'Logam & Kaleng';
      case 'paper':
        return 'Kertas & Dokumen';
      case 'plastic':
        return 'Sampah Plastik';
      case 'shoes':
        return 'Sepatu & Alas Kaki';
      case 'trash':
        return 'Residu / Campuran';
      case 'white-glass':
      case 'glass':
        return 'Kaca Bening';
      default:
        return className;
    }
  }
}
