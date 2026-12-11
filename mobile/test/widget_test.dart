import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/domain/entities/prediction_result.dart';
import 'package:mobile/domain/entities/waste_guide_category.dart';
import 'package:mobile/domain/repositories/waste_repository.dart';
import 'package:mobile/presentation/providers/scan_provider.dart';

class _FakeWasteRepository implements WasteRepository {
  _FakeWasteRepository({this.shouldFail = false});

  final bool shouldFail;

  @override
  Future<Map<String, dynamic>> checkHealth() async => {'online': true};

  @override
  Future<bool> clearHistory() async => true;

  @override
  Future<List<HistoryItem>> getHistory({int limit = 50}) async => [];

  @override
  Future<PredictionResult> predictWaste(
    Uint8List imageBytes, {
    String filename = 'waste_image.jpg',
  }) async {
    if (shouldFail) {
      throw Exception('Backend offline');
    }
    return PredictionResult(
      success: true,
      filename: filename,
      className: 'Plastic',
      confidence: 0.9,
      confidencePercentage: 90,
      processingTimeMs: 12,
      modelType: 'keras_h5',
      wasteDetail: WasteDetail(
        binColor: 'Kuning',
        binColorHex: '#f59e0b',
        binName: 'Tempat Sampah Anorganik Plastik (Kuning)',
        binIcon: '',
        decomposition: '20 tahun',
        recommendations: const ['Bilas botol'],
        carbonImpact: '0.18 kg CO2',
        isRecyclable: true,
        description: 'Plastik',
      ),
      probabilities: const {'Plastic': 0.9},
      timestamp: DateTime(2026, 1, 1),
    );
  }
}

void main() {
  group('ScanProvider', () {
    test('classify sukses mengisi lastResult', () async {
      final provider = ScanProvider(_FakeWasteRepository());
      provider.setImage(Uint8List.fromList([1, 2, 3]), name: 'foto.jpg');

      final ok = await provider.classify();

      expect(ok, isTrue);
      expect(provider.lastResult?.className, 'Plastic');
      expect(provider.errorMessage, isNull);
    });

    test('classify gagal mengisi errorMessage', () async {
      final provider = ScanProvider(_FakeWasteRepository(shouldFail: true));
      provider.setImage(Uint8List.fromList([1, 2, 3]), name: 'foto.jpg');

      final ok = await provider.classify();

      expect(ok, isFalse);
      expect(provider.errorMessage, contains('Backend offline'));
    });
  });

  test('panduan memiliki 12 kategori sampah', () {
    expect(WasteGuideCategory.getCategories().length, 12);
  });
}
