import 'package:flutter/foundation.dart';

import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/waste_repository.dart';

/// State management konfigurasi server dan status koneksi backend.
class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _settingsRepository;
  final WasteRepository _wasteRepository;

  SettingsProvider(this._settingsRepository, this._wasteRepository);

  String _baseUrl = '';
  bool _isBackendOnline = false;
  bool _isTesting = false;
  String? _testResult;
  bool _isTestSuccess = false;

  String get baseUrl => _baseUrl;
  bool get isBackendOnline => _isBackendOnline;
  bool get isTesting => _isTesting;
  String? get testResult => _testResult;
  bool get isTestSuccess => _isTestSuccess;

  Future<void> load() async {
    _baseUrl = await _settingsRepository.getBaseUrl();
    notifyListeners();
    await refreshHealth();
  }

  Future<void> saveBaseUrl(String url) async {
    await _settingsRepository.setBaseUrl(url);
    _baseUrl = await _settingsRepository.getBaseUrl();
    notifyListeners();
    await testConnection();
  }

  Future<void> refreshHealth() async {
    final res = await _wasteRepository.checkHealth();
    _isBackendOnline = res['online'] == true;
    notifyListeners();
  }

  Future<void> testConnection() async {
    _isTesting = true;
    _testResult = null;
    notifyListeners();

    final res = await _wasteRepository.checkHealth();

    _isTesting = false;
    _isTestSuccess = res['online'] == true;
    _isBackendOnline = _isTestSuccess;
    final modelStatus = res['model_loaded'] == true
        ? 'Model AI aktif'
        : 'Mode heuristic fallback';
    _testResult = _isTestSuccess
        ? 'Terhubung ke FastAPI (${res['message']} • $modelStatus)'
        : 'Gagal terhubung: ${res['message']}';
    notifyListeners();
  }
}
