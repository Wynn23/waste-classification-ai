import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/prediction_result.dart';
import '../models/waste_guide_model.dart';
import '../widgets/category_badge.dart';
import '../widgets/confidence_bar.dart';
import '../widgets/glass_card.dart';

class ResultScreen extends StatelessWidget {
  final PredictionResult result;
  final Uint8List? imageBytes;
  final VoidCallback onScanAgain;

  const ResultScreen({
    super.key,
    required this.result,
    this.imageBytes,
    required this.onScanAgain,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF059669);
    final classColor = WasteGuideCategory.getColorForClass(result.className);
    final classIcon = WasteGuideCategory.getIconForClass(result.className);

    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: CustomScrollView(
        slivers: [
          // Gradient SliverAppBar
          SliverAppBar(
            expandedHeight: 60,
            pinned: true,
            backgroundColor: const Color(0xFF0B1120),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      classColor.withAlpha(40),
                      const Color(0xFF0B1120),
                    ],
                  ),
                ),
              ),
              titlePadding: const EdgeInsets.only(left: 56, bottom: 14),
              title: const Text(
                'Hasil Analisis AI',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Image Preview & Result Overlay Card
                GlassCard(
                  padding: const EdgeInsets.all(0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (imageBytes != null && imageBytes!.isNotEmpty)
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                              child: Image.memory(
                                imageBytes!,
                                height: 230,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            // Bottom gradient overlay
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 80,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      const Color(0xFF1A2940).withAlpha(220),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Container(
                          height: 140,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [classColor.withAlpha(30), const Color(0xFF1A2940)],
                            ),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                          ),
                          child: Center(
                            child: Text(classIcon, style: const TextStyle(fontSize: 60)),
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CategoryBadge(className: result.className, isLarge: true),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAB308).withAlpha(15),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFFEAB308).withAlpha(30)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.bolt, size: 14, color: Color(0xFFEAB308)),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${result.processingTimeMs.toStringAsFixed(0)} ms',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFEAB308),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // Confidence Bar
                            ConfidenceBar(
                              label: 'Tingkat Keyakinan AI',
                              percentage: result.confidencePercentage,
                              activeColor: classColor,
                              height: 12,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Bin Recommendation Card
                GlassCard(
                  gradient: LinearGradient(
                    colors: [
                      classColor.withAlpha(20),
                      const Color(0xFF1A2940).withAlpha(200),
                    ],
                  ),
                  borderColor: classColor.withAlpha(50),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [classColor, classColor.withAlpha(200)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: classColor.withAlpha(60),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.delete, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Rekomendasi Wadah Pemilahan:',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF94A3B8)),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              result.wasteDetail.binColor,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: classColor),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Estimasi Penguraian: ${result.wasteDetail.decomposition}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3R Recommendations List
                if (result.wasteDetail.recommendations.isNotEmpty)
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Color(0xFF059669), Color(0xFF06B6D4)],
                              ).createShader(bounds),
                              child: const Icon(Icons.recycling, size: 22, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Langkah Daur Ulang (3R)',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...result.wasteDetail.recommendations.map(
                          (rec) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withAlpha(30),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check, size: 12, color: primaryColor),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    rec,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFFCBD5E1),
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),

                // Probabilities Breakdown for all 6 classes
                if (result.probabilities.isNotEmpty)
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Distribusi Probabilitas Kelas',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...result.probabilities.entries.map((entry) {
                          final probPercent = entry.value * 100;
                          final cColor = WasteGuideCategory.getColorForClass(entry.key);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: ConfidenceBar(
                              label: entry.key,
                              percentage: probPercent,
                              activeColor: cColor,
                              height: 8,
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),

                // Action Button
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF059669), Color(0xFF06B6D4)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withAlpha(50),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onScanAgain();
                    },
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text(
                      'Scan Sampah Lainnya',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
