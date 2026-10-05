import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyBaseUrl = 'wasteai_base_url';
  static const String _keyAuthToken = 'wasteai_auth_token';
  static const String _keyUserData = 'wasteai_user_info';

  static String getDefaultBaseUrl() {
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Default Android emulator IP pointing to host machine
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBaseUrl) ?? getDefaultBaseUrl();
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    String sanitized = url.trim();
    if (sanitized.endsWith('/')) {
      sanitized = sanitized.substring(0, sanitized.length - 1);
    }
    await prefs.setString(_keyBaseUrl, sanitized);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAuthToken);
  }

  static Future<void> setToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_keyAuthToken);
    } else {
      await prefs.setString(_keyAuthToken, token);
    }
  }

  static Future<void> saveUserProfile({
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

  static Future<Map<String, String>?> getUserProfile() async {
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

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAuthToken);
    await prefs.remove('${_keyUserData}_username');
    await prefs.remove('${_keyUserData}_email');
    await prefs.remove('${_keyUserData}_fullname');
  }
}
