import 'dart:typed_data';

import '../../domain/entities/prediction_result.dart';
import '../../domain/repositories/waste_repository.dart';
import '../datasources/waste_remote_data_source.dart';

class WasteRepositoryImpl implements WasteRepository {
  final WasteRemoteDataSource remoteDataSource;

  WasteRepositoryImpl(this.remoteDataSource);

  @override
  Future<Map<String, dynamic>> checkHealth() {
    return remoteDataSource.checkHealth();
  }

  @override
  Future<PredictionResult> predictWaste(
    Uint8List imageBytes, {
    String filename = 'waste_image.jpg',
  }) {
    return remoteDataSource.predictWaste(imageBytes, filename: filename);
  }

  @override
  Future<List<HistoryItem>> getHistory({int limit = 50}) {
    return remoteDataSource.getHistory(limit: limit);
  }

  @override
  Future<bool> clearHistory() {
    return remoteDataSource.clearHistory();
  }
}
