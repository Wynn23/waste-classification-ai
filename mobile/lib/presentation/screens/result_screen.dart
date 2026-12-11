import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../domain/entities/prediction_result.dart';
import '../../domain/entities/waste_guide_category.dart';
import '../theme/app_theme.dart';
import '../widgets/confidence_bar.dart';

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
    final classColor = WasteGuideCategory.getColorForClass(result.className);
    final indoName = WasteGuideCategory.getIndoNameForClass(result.className);
    final onColor = ThemeData.estimateBrightnessForColor(classColor) == Brightness.dark
        ? AppColors.panel
        : AppColors.ink;

    final conf = result.confidencePercentage;
    final bool isHighConf = conf >= 85.0;
    final bool isMedConf = conf >= 60.0 && conf < 85.0;
    final qualityLabel = isHighConf
        ? 'Akurasi tinggi'
        : (isMedConf ? 'Akurasi cukup' : 'Keyakinan rendah, cek pencahayaan');

    final sortedProbabilities = result.probabilities.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: AppColors.concrete,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(6, 8, 16, 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 22),
                    tooltip: 'Kembali',
                  ),
                  Text('Hasil klasifikasi', style: appText(size: 16, weight: FontWeight.w800)),
                  const Spacer(),
                  Text(
                    '${result.processingTimeMs.toStringAsFixed(0)} ms',
                    style: appText(size: 11, weight: FontWeight.w700, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  // Band material
                  Container(
                    decoration: BoxDecoration(
                      color: classColor,
                      border: Border.all(color: AppColors.ink, width: 2),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                indoName,
                                style: appText(size: 22, weight: FontWeight.w800, color: onColor, height: 1.05, letterSpacing: -0.4),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Kelas model: ${result.className}',
                                style: appText(size: 11, weight: FontWeight.w700, color: onColor.withAlpha(210)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${result.confidencePercentage.toStringAsFixed(1)}%',
                              style: appText(size: 34, weight: FontWeight.w800, color: onColor, height: 1.0, letterSpacing: -1),
                            ),
                            Text(
                              'keyakinan',
                              style: appText(size: 10, weight: FontWeight.w700, color: onColor.withAlpha(200)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      AppTag(
                        label: qualityLabel,
                        color: isHighConf
                            ? AppColors.organic
                            : (isMedConf ? AppColors.paper : AppColors.signalDeep),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Preview
                  if (imageBytes != null && imageBytes!.isNotEmpty)
                    Container(
                      decoration: BoxDecoration(border: Border.all(color: AppColors.ink, width: 2)),
                      child: Image.memory(imageBytes!, height: 220, width: double.infinity, fit: BoxFit.cover),
                    ),
                  if (imageBytes != null && imageBytes!.isNotEmpty) const SizedBox(height: 14),

                  // Bin
                  AppPanel(
                    child: Row(
                      children: [
                        Container(width: 44, height: 44, color: classColor, child: const SizedBox()),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Buang ke wadah', style: appText(size: 10, weight: FontWeight.w800, color: AppColors.inkSoft)),
                              const SizedBox(height: 2),
                              Text(
                                result.wasteDetail.binName.isNotEmpty
                                    ? result.wasteDetail.binName
                                    : result.wasteDetail.binColor,
                                style: appText(size: 14, weight: FontWeight.w800, height: 1.2),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: AppPanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Terurai dalam', style: appText(size: 10, weight: FontWeight.w800, color: AppColors.inkSoft)),
                                const SizedBox(height: 4),
                                Text(
                                  result.wasteDetail.decomposition,
                                  style: appText(size: 15, weight: FontWeight.w800, height: 1.2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppPanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Dampak jika dipilah', style: appText(size: 10, weight: FontWeight.w800, color: AppColors.inkSoft)),
                                const SizedBox(height: 4),
                                Text(
                                  result.wasteDetail.carbonImpact,
                                  style: appText(size: 12, weight: FontWeight.w700, height: 1.35),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (result.wasteDetail.recommendations.isNotEmpty)
                    AppPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Langkah penanganan', style: appText(size: 14, weight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          ...result.wasteDetail.recommendations.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final tip = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    color: AppColors.signal,
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${idx + 1}',
                                      style: appText(size: 10, weight: FontWeight.w800),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      tip,
                                      style: appText(size: 12, color: AppColors.ink, height: 1.45),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),

                  if (sortedProbabilities.isNotEmpty)
                    AppPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Peluang tiap kategori', style: appText(size: 14, weight: FontWeight.w800)),
                          const SizedBox(height: 12),
                          ...sortedProbabilities.map((entry) {
                            final isTop = entry.key == result.className;
                            final cColor = WasteGuideCategory.getColorForClass(entry.key);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 9.0),
                              child: ConfidenceBar(
                                label: WasteGuideCategory.getIndoNameForClass(entry.key),
                                percentage: entry.value * 100,
                                activeColor: isTop ? cColor : AppColors.ink.withAlpha(60),
                                height: 8,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),

                  AppPrimaryButton(
                    label: 'Pindai sampah lain',
                    icon: Icons.camera_alt_outlined,
                    onPressed: () {
                      Navigator.pop(context);
                      onScanAgain();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
