import 'dart:typed_data';

import '../entities/prediction_result.dart';

/// Kontrak (abstraksi) akses data klasifikasi sampah.
/// Lapisan Presentation hanya bergantung pada antarmuka ini, bukan implementasi.
abstract class WasteRepository {
  Future<Map<String, dynamic>> checkHealth();

  Future<PredictionResult> predictWaste(
    Uint8List imageBytes, {
    String filename,
  });

  Future<List<HistoryItem>> getHistory({int limit});

  Future<bool> clearHistory();
}
