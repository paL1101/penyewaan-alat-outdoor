import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/equipment.dart';
import '../models/exceptions.dart';
import 'auth_service.dart';

typedef JsonMap = Map<String, dynamic>;
typedef HeaderMap = Map<String, String>;

class EquipmentApiService {
  final AuthService _authService;

  EquipmentApiService(this._authService);

  /// Catatan: return Map<String, String> untuk header HTTP
  Future<HeaderMap> _requestHeaders() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw UnauthorizedException();
    }
    return {
      'apikey': AppConfig.supabaseAnonKey,
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  void _checkConfig() {
    if (!AppConfig.isConfigured) {
      throw ServerRejectedException(
        0,
        'SUPABASE_URL atau SUPABASE_ANON_KEY belum diisi.',
      );
    }
  }

  void _handleHttpError(http.Response response) {
    if (response.statusCode == 401) {
      throw UnauthorizedException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String detail = response.body;
      try {
        final decoded = jsonDecode(response.body) as JsonMap;
        detail = (decoded['message'] ?? decoded['error'] ?? response.body)
            .toString();
      } catch (_) {}
      throw ServerRejectedException(response.statusCode, detail);
    }
  }

  /// GET: ambil semua alat milik user yang login
  Future<List<Equipment>> fetchAll() async {
    _checkConfig();
    final uri = Uri.parse(
      '${AppConfig.supabaseUrl}/rest/v1/equipment?select=*&order=created_at.desc',
    );
    try {
      final response = await http
          .get(uri, headers: await _requestHeaders())
          .timeout(const Duration(seconds: 12));

      _handleHttpError(response);

      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((item) => Equipment.fromJson(item as JsonMap))
          .toList();
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw NetworkException('Koneksi habis waktu. Server tidak merespons.');
    } on http.ClientException {
      throw NetworkException('Gagal terhubung ke server.');
    }
  }

  /// POST: tambah satu alat baru ke server
  Future<void> create(Equipment equipment) async {
    _checkConfig();
    final uri = Uri.parse('${AppConfig.supabaseUrl}/rest/v1/equipment');
    try {
      final headers = await _requestHeaders();
      headers['Prefer'] = 'return=minimal';

      final response = await http
          .post(
            uri,
            headers: headers,
            body: jsonEncode(equipment.toSupabaseJson()),
          )
          .timeout(const Duration(seconds: 12));

      _handleHttpError(response);
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw NetworkException('Koneksi habis waktu. Server tidak merespons.');
    } on http.ClientException {
      throw NetworkException('Gagal terhubung ke server.');
    }
  }

  /// DELETE: hapus satu alat dari server berdasarkan ID
  Future<void> delete(String id) async {
    _checkConfig();
    final uri = Uri.parse(
      '${AppConfig.supabaseUrl}/rest/v1/equipment?id=eq.$id',
    );
    try {
      final response = await http
          .delete(uri, headers: await _requestHeaders())
          .timeout(const Duration(seconds: 12));

      _handleHttpError(response);
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw NetworkException('Koneksi habis waktu. Server tidak merespons.');
    } on http.ClientException {
      throw NetworkException('Gagal terhubung ke server.');
    }
  }
}