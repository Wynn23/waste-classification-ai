import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../domain/entities/prediction_result.dart';
import 'local_data_source.dart';

/// Komunikasi data antara aplikasi Flutter dan Backend FastAPI (REST).
/// Mencakup endpoint health, prediksi Computer Vision, dan riwayat.
class WasteRemoteDataSource {
  final LocalDataSource localDataSource;

  WasteRemoteDataSource(this.localDataSource);

  Future<Map<String, String>> _headers({bool isMultipart = false}) async {
    final token = await localDataSource.getToken();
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

  /// Memeriksa status koneksi ke backend.
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final baseUrl = await localDataSource.getBaseUrl();
      final uri = Uri.parse('$baseUrl/');
      final response =
          await http.get(uri).timeout(const Duration(seconds: 30));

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

  /// Mengirim gambar ke endpoint AI /predict.
  Future<PredictionResult> predictWaste(
    Uint8List imageBytes, {
    String filename = 'waste_image.jpg',
  }) async {
    try {
      final baseUrl = await localDataSource.getBaseUrl();
      final uri = Uri.parse('$baseUrl/predict');
      final headers = await _headers(isMultipart: true);

      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(headers);
      request.files.add(
        http.MultipartFile.fromBytes('file', imageBytes, filename: filename),
      );

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 60));
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(responseBody);
        return PredictionResult.fromJson(json);
      }

      String errorMsg = 'Gagal memproses gambar (${streamedResponse.statusCode})';
      try {
        final errJson = jsonDecode(responseBody);
        if (errJson['detail'] != null) {
          errorMsg = _extractErrorMessage(errJson['detail'], errorMsg);
        }
      } catch (_) {}
      throw Exception(errorMsg);
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        throw Exception(
          'Tidak dapat terhubung ke Backend FastAPI. Pastikan IP Server sudah benar di Pengaturan.',
        );
      }
      rethrow;
    }
  }

  /// Mengambil riwayat klasifikasi dari database backend.
  Future<List<HistoryItem>> getHistory({int limit = 50}) async {
    try {
      final baseUrl = await localDataSource.getBaseUrl();
      final uri = Uri.parse('$baseUrl/history?limit=$limit');
      final headers = await _headers();

      final response =
          await http.get(uri, headers: headers).timeout(const Duration(seconds: 8));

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

  /// Menghapus seluruh riwayat klasifikasi.
  Future<bool> clearHistory() async {
    try {
      final baseUrl = await localDataSource.getBaseUrl();
      final uri = Uri.parse('$baseUrl/history');
      final headers = await _headers();

      final response =
          await http.delete(uri, headers: headers).timeout(const Duration(seconds: 8));
      return response.statusCode == 200;
    } catch (e) {
      return false;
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
