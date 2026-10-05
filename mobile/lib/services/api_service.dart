import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/prediction_result.dart';
import 'storage_service.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders({bool isMultipart = false}) async {
    final token = await StorageService.getToken();
    final headers = <String, String>{};
    if (!isMultipart) {
      headers['Content-Type'] = 'application/json';
      headers['Accept'] = 'application/json';
    }
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Memeriksa status koneksi ke Backend FastAPI
  static Future<Map<String, dynamic>> checkHealth() async {
    try {
      final baseUrl = await StorageService.getBaseUrl();
      final uri = Uri.parse('$baseUrl/');
      final response = await http.get(uri).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'online': true,
          'message': data['message'] ?? 'Backend Online',
          'model_loaded': data['model_loaded'] ?? false,
          'version': data['version'] ?? '1.1.0',
        };
      }
      return {'online': false, 'message': 'Status code ${response.statusCode}'};
    } catch (e) {
      return {'online': false, 'message': e.toString()};
    }
  }

  /// Mengirim gambar ke endpoint AI /predict (kompatibel Web & Mobile)
  static Future<PredictionResult> predictWaste(Uint8List imageBytes, {String filename = 'waste_image.jpg'}) async {
    try {
      final baseUrl = await StorageService.getBaseUrl();
      final uri = Uri.parse('$baseUrl/predict');
      final headers = await _getHeaders(isMultipart: true);

      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(headers);

      final multipartFile = http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: filename,
      );
      request.files.add(multipartFile);

      final streamedResponse = await request.send().timeout(const Duration(seconds: 25));
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(responseBody);
        return PredictionResult.fromJson(json);
      } else {
        String errorMsg = 'Gagal memproses gambar (${streamedResponse.statusCode})';
        try {
          final errJson = jsonDecode(responseBody);
          if (errJson['detail'] != null) {
            errorMsg = _extractErrorMessage(errJson['detail'], errorMsg);
          }
        } catch (_) {}
        throw Exception(errorMsg);
      }
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('TimeoutException')) {
        throw Exception('Tidak dapat terhubung ke Backend FastAPI. Pastikan IP Server sudah benar di Pengaturan.');
      }
      rethrow;
    }
  }

  /// Mengambil riwayat klasifikasi dari SQLite backend
  static Future<List<HistoryItem>> getHistory({int limit = 50}) async {
    try {
      final baseUrl = await StorageService.getBaseUrl();
      final uri = Uri.parse('$baseUrl/history?limit=$limit');
      final headers = await _getHeaders();

      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> items = data['items'] ?? [];
        return items.map((item) => HistoryItem.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Menghapus seluruh riwayat klasifikasi
  static Future<bool> clearHistory() async {
    try {
      final baseUrl = await StorageService.getBaseUrl();
      final uri = Uri.parse('$baseUrl/history');
      final headers = await _getHeaders();

      final response = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 8));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static String _extractErrorMessage(dynamic detail, String defaultMsg) {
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

  /// Autentikasi Pengguna: Login
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final baseUrl = await StorageService.getBaseUrl();
      final uri = Uri.parse('$baseUrl/auth/login');

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username_or_email': username, 'username': username, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final token = data['access_token'];
        final user = data['user'];
        await StorageService.setToken(token);
        if (user != null) {
          await StorageService.saveUserProfile(
            username: user['username'] ?? username,
            email: user['email'] ?? '',
            fullName: user['full_name'],
          );
        }
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': _extractErrorMessage(data['detail'], 'Login gagal. Periksa username dan password.'),
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  /// Autentikasi Pengguna: Registrasi
  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final baseUrl = await StorageService.getBaseUrl();
      final uri = Uri.parse('$baseUrl/auth/register');

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'full_name': fullName ?? username,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        final token = data['access_token'];
        final user = data['user'];
        await StorageService.setToken(token);
        if (user != null) {
          await StorageService.saveUserProfile(
            username: user['username'] ?? username,
            email: user['email'] ?? email,
            fullName: user['full_name'],
          );
        }
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': _extractErrorMessage(data['detail'], 'Registrasi gagal.'),
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  /// Mengambil profil akun user yang sedang aktif
  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return null;

      final baseUrl = await StorageService.getBaseUrl();
      final uri = Uri.parse('$baseUrl/auth/me');
      final headers = await _getHeaders();

      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await StorageService.saveUserProfile(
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
}
