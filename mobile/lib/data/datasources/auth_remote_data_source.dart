import 'dart:convert';

import 'package:http/http.dart' as http;

import 'local_data_source.dart';

/// Komunikasi data autentikasi pengguna ke Backend FastAPI.
class AuthRemoteDataSource {
  final LocalDataSource localDataSource;

  AuthRemoteDataSource(this.localDataSource);

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final baseUrl = await localDataSource.getBaseUrl();
      final uri = Uri.parse('$baseUrl/auth/login');

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username_or_email': username,
              'username': username,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final token = data['access_token'];
        final user = data['user'];
        await localDataSource.setToken(token);
        if (user != null) {
          await localDataSource.saveUserProfile(
            username: user['username'] ?? username,
            email: user['email'] ?? '',
            fullName: user['full_name'],
          );
        }
        return {'success': true, 'data': data};
      }

      return {
        'success': false,
        'message': _extractErrorMessage(
          data['detail'],
          'Login gagal. Periksa username dan password.',
        ),
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final baseUrl = await localDataSource.getBaseUrl();
      final uri = Uri.parse('$baseUrl/auth/register');

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'email': email,
              'password': password,
              'full_name': fullName ?? username,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        final token = data['access_token'];
        final user = data['user'];
        await localDataSource.setToken(token);
        if (user != null) {
          await localDataSource.saveUserProfile(
            username: user['username'] ?? username,
            email: user['email'] ?? email,
            fullName: user['full_name'],
          );
        }
        return {'success': true, 'data': data};
      }

      return {
        'success': false,
        'message': _extractErrorMessage(data['detail'], 'Registrasi gagal.'),
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final token = await localDataSource.getToken();
      if (token == null) return null;

      final baseUrl = await localDataSource.getBaseUrl();
      final uri = Uri.parse('$baseUrl/auth/me');

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await localDataSource.saveUserProfile(
          username: data['username'],
          email: data['email'],
          fullName: data['full_name'],
        );
        return data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String _extractErrorMessage(dynamic detail, String defaultMsg) {
    if (detail == null) return defaultMsg;
    if (detail is String) return detail;
    if (detail is List && detail.isNotEmpty) {
      final first = detail.first;
      if (first is Map && first.containsKey('msg')) {
        return first['msg'].toString();
      }
      return detail.map((e) => e.toString()).join(', ');
    }
    if (detail is Map && detail.containsKey('msg')) {
      return detail['msg'].toString();
    }
    return detail.toString();
  }
}
