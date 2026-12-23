/// Konfigurasi alamat backend WasteAI.
class ApiConfig {
  /// Base URL yang bisa diinjeksi saat build APK:
  /// flutter build apk --release --dart-define=WASTE_AI_API_BASE_URL=https://api.domain.com
  static const String envBaseUrl =
      String.fromEnvironment('WASTE_AI_API_BASE_URL', defaultValue: '');

  /// Backend cloud produksi yang dipakai otomatis pada build release
  /// apabila WASTE_AI_API_BASE_URL tidak diinjeksi saat build.
  static const String productionBaseUrl =
      'https://wasteai-backend-production.up.railway.app';
}
