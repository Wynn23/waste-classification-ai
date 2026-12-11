/// Kontrak penyimpanan konfigurasi lokal (base URL server, token, profil).
abstract class SettingsRepository {
  Future<String> getBaseUrl();

  Future<void> setBaseUrl(String url);

  Future<String?> getToken();

  Future<void> setToken(String? token);
}
