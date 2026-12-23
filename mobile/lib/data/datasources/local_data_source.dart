import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/api_config.dart';

/// Sumber data lokal (on-device) untuk konfigurasi server, token, dan profil.
/// Bagian dari lapisan Data pada Clean Architecture.
class LocalDataSource {
  static const String _keyBaseUrl = 'wasteai_base_url';
  static const String _keyAuthToken = 'wasteai_auth_token';
  static const String _keyUserData = 'wasteai_user_info';

  String getDefaultBaseUrl() {
    if (ApiConfig.envBaseUrl.isNotEmpty) {
      return _stripTrailingSlashes(ApiConfig.envBaseUrl);
    }
    if (kReleaseMode) {
      return ApiConfig.productionBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  String _stripTrailingSlashes(String url) {
    var sanitized = url.trim();
    while (sanitized.endsWith('/')) {
      sanitized = sanitized.substring(0, sanitized.length - 1);
    }
    return sanitized;
  }

  Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBaseUrl) ?? getDefaultBaseUrl();
  }

  Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    String sanitized = url.trim();
    if (sanitized.isNotEmpty &&
        !sanitized.startsWith('http://') &&
        !sanitized.startsWith('https://')) {
      final isLocal = sanitized.startsWith('localhost') ||
          sanitized.startsWith('127.0.0.1') ||
          sanitized.startsWith('10.0.2.2') ||
          sanitized.startsWith('192.168.');
      sanitized = '${isLocal ? 'http' : 'https'}://$sanitized';
    }
    await prefs.setString(_keyBaseUrl, _stripTrailingSlashes(sanitized));
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAuthToken);
  }

  Future<void> setToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_keyAuthToken);
    } else {
      await prefs.setString(_keyAuthToken, token);
    }
  }

  Future<void> saveUserProfile({
    required String username,
    required String email,
    String? fullName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${_keyUserData}_username', username);
    await prefs.setString('${_keyUserData}_email', email);
    if (fullName != null) {
      await prefs.setString('${_keyUserData}_fullname', fullName);
    }
  }

  Future<Map<String, String>?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('${_keyUserData}_username');
    final email = prefs.getString('${_keyUserData}_email');
    final fullname = prefs.getString('${_keyUserData}_fullname');

    if (username != null && email != null) {
      return {
        'username': username,
        'email': email,
        'full_name': fullname ?? username,
      };
    }
    return null;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAuthToken);
    await prefs.remove('${_keyUserData}_username');
    await prefs.remove('${_keyUserData}_email');
    await prefs.remove('${_keyUserData}_fullname');
  }
}
