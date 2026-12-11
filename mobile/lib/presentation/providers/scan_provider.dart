import 'package:flutter/foundation.dart';

import '../../domain/entities/prediction_result.dart';
import '../../domain/repositories/waste_repository.dart';

/// State management untuk proses pemindaian (upload gambar + inferensi AI/CV).
class ScanProvider extends ChangeNotifier {
  final WasteRepository _repository;

  ScanProvider(this._repository);

  Uint8List? _imageBytes;
  String _imageName = 'waste.jpg';
  bool _isLoading = false;
  String? _errorMessage;
  PredictionResult? _lastResult;

  Uint8List? get imageBytes => _imageBytes;
  String get imageName => _imageName;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PredictionResult? get lastResult => _lastResult;
  bool get hasImage => _imageBytes != null;

  void setImage(Uint8List bytes, {required String name}) {
    _imageBytes = bytes;
    _imageName = name;
    _errorMessage = null;
    notifyListeners();
  }

  void clearImage() {
    _imageBytes = null;
    _imageName = 'waste.jpg';
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<bool> classify() async {
    if (_imageBytes == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastResult = await _repository.predictWaste(
        _imageBytes!,
        filename: _imageName,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
