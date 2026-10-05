import 'package:flutter/material.dart';

class WasteGuideCategory {
  final String id;
  final String name;
  final String binColorName;
  final Color binColor;
  final String icon;
  final String decomposition;
  final String description;
  final List<String> examples;
  final List<String> tips;

  WasteGuideCategory({
    required this.id,
    required this.name,
    required this.binColorName,
    required this.binColor,
    required this.icon,
    required this.decomposition,
    required this.description,
    required this.examples,
    required this.tips,
  });

  static List<WasteGuideCategory> getCategories() {
    return [
      WasteGuideCategory(
        id: 'Organic',
        name: 'Sampah Organik',
        binColorName: 'Tempat Sampah Hijau',
        binColor: const Color(0xFF10B981),
        icon: '🌿',
        decomposition: '2 minggu - 6 bulan',
        description: 'Limbah yang berasal dari sisa makhluk hidup dan mudah terurai secara hayati oleh mikroorganisme.',
        examples: ['Sisa makanan', 'Kulit buah & sayur', 'Daun kering', 'Ampas kopi/teh', 'Ranting pohon'],
        tips: [
          'Dapat diolah menjadi pupuk kompos berkualitas tinggi.',
          'Gunakan metode biopori atau maggot BSF untuk pengomposan cepat.',
          'Pisahkan dari kantong plastik saat membuang.',
        ],
      ),
      WasteGuideCategory(
        id: 'Plastic',
        name: 'Sampah Plastik',
        binColorName: 'Tempat Sampah Kuning',
        binColor: const Color(0xFFF59E0B),
        icon: '🧴',
        decomposition: '20 - 500 tahun',
        description: 'Material polimer sintesis yang sangat sulit terurai secara alami dan berisiko mencemari ekosistem laut.',
        examples: ['Botol PET (air mineral)', 'Kantong kresek', 'Kemasan sachet', 'Gelas cup plastik', 'Sedotan'],
        tips: [
          'Kosongkan, bilas sisa cairan, dan remas botol untuk menghemat volume.',
          'Bawa ke Bank Sampah atau drop point daur ulang terdekat.',
          'Kurangi penggunaan plastik sekali pakai dengan membawa tumbler & tas belanja.',
        ],
      ),
      WasteGuideCategory(
        id: 'Paper',
        name: 'Sampah Kertas',
        binColorName: 'Tempat Sampah Biru',
        binColor: const Color(0xFF3B82F6),
        icon: '📄',
        decomposition: '2 - 6 minggu',
        description: 'Produk olahan serat kayu yang dapat didaur ulang berkali-kali menjadi bubur kertas (*pulp*).',
        examples: ['Koran bekas', 'Buku tulis', 'Kertas HVS/dokumen', 'Majalah', 'Brosur'],
        tips: [
          'Jaga agar kertas tetap kering dan bersih dari minyak atau sisa makanan.',
          'Lipat rapi dan ikat sebelum disalurkan ke pengepul/bank sampah.',
          'Gunakan kedua sisi kertas sebelum dibuang.',
        ],
      ),
      WasteGuideCategory(
        id: 'Cardboard',
        name: 'Kardus & Karton',
        binColorName: 'Tempat Sampah Cokelat',
        binColor: const Color(0xFFD97706),
        icon: '📦',
        decomposition: '2 - 3 bulan',
        description: 'Bahan kemasan tebal berlapis bergelombang (*corrugated*) yang sangat bernilai tinggi dalam industri daur ulang.',
        examples: ['Kardus paket belanja online', 'Kardus susu/makanan', 'Box sepatu', 'Karton kemasan'],
        tips: [
          'Bongkar dan pipihkan kardus hingga rata untuk mempermudah penyimpanan.',
          'Lepaskan selotip plastik dan lakban yang menempel jika memungkinkan.',
          'Hindari membasahi kardus agar serat tetap kuat.',
        ],
      ),
      WasteGuideCategory(
        id: 'Metal',
        name: 'Sampah Logam',
        binColorName: 'Tempat Sampah Abu-abu',
        binColor: const Color(0xFF64748B),
        icon: '🥫',
        decomposition: '50 - 500 tahun',
        description: 'Limbah berbahan aluminium, besi, baja, atau seng yang dapat dilebur dan didaur ulang tanpa batas tanpa kehilangan kualitas.',
        examples: ['Kaleng minuman soda', 'Kaleng susu/biskuit', 'Tutup botol logam', 'Paku & kawat bekas', 'Peralatan masak rusak'],
        tips: [
          'Bilas kaleng dari sisa isi makanan untuk mencegah bau dan serangga.',
          'Penyetkan kaleng aluminium untuk menghemat ruang.',
          'Pisahkan logam tajam dalam wadah aman agar tidak melukai petugas kebersihan.',
        ],
      ),
      WasteGuideCategory(
        id: 'Glass',
        name: 'Sampah Kaca',
        binColorName: 'Tempat Sampah Cyan / Merah',
        binColor: const Color(0xFF06B6D4),
        icon: '🍾',
        decomposition: '1.000.000+ tahun',
        description: 'Bahan anorganik padat yang tidak dapat terurai secara biologis tetapi dapat dilebur 100% menjadi botol baru berkali-kali.',
        examples: ['Botol sirup/kecap kaca', 'Toples selai', 'Pecahan piring/gelas kaca', 'Kaca jendela'],
        tips: [
          'Bilas bersih dan lepas tutup botol.',
          'Bungkus pecahan kaca dengan koran/kardus tebal dan beri tanda peringatan.',
          'Utamakan menggunakan kembali botol kaca utuh untuk wadah serbaguna.',
        ],
      ),
    ];
  }

  static Color getColorForClass(String className) {
    switch (className.toLowerCase().trim()) {
      case 'organic':
        return const Color(0xFF10B981);
      case 'plastic':
        return const Color(0xFFF59E0B);
      case 'paper':
        return const Color(0xFF3B82F6);
      case 'cardboard':
        return const Color(0xFFD97706);
      case 'metal':
        return const Color(0xFF64748B);
      case 'glass':
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF6B7280);
    }
  }

  static String getIconForClass(String className) {
    switch (className.toLowerCase().trim()) {
      case 'organic':
        return '🌿';
      case 'plastic':
        return '🧴';
      case 'paper':
        return '📄';
      case 'cardboard':
        return '📦';
      case 'metal':
        return '🥫';
      case 'glass':
        return '🍾';
      default:
        return '🗑️';
    }
  }
}
