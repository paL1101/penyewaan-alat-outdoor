import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/exceptions.dart';

class AuthService {
  static const _tokenKey = 'supabase_access_token';
  static const _userIdKey = 'supabase_user_id';
  static const _emailKey = 'supabase_user_email';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getToken() => _storage.read(key: _tokenKey);
  Future<String?> getUserId() => _storage.read(key: _userIdKey);
  Future<String?> getEmail() => _storage.read(key: _emailKey);

  Future<bool> hasSession() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Mendaftar akun baru lewat REST API Supabase Auth
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    await _authenticate(
      path: '/auth/v1/signup',
      email: email,
      password: password,
    );
  }

  /// Masuk akun lewat REST API Supabase Auth
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _authenticate(
      path: '/auth/v1/token?grant_type=password',
      email: email,
      password: password,
    );
  }

  Future<void> _authenticate({
    required String path,
    required String email,
    required String password,
  }) async {
    if (!AppConfig.isConfigured) {
      throw ServerRejectedException(
        0,
        'SUPABASE_URL atau SUPABASE_ANON_KEY belum diisi (--dart-define-from-file=.env.json).',
      );
    }

    final uri = Uri.parse('${AppConfig.supabaseUrl}$path');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'apikey': AppConfig.supabaseAnonKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 12));

      final body = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode == 401) {
        throw UnauthorizedException();
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final msg = body['msg'] ??
            body['error_description'] ??
            body['error'] ??
            'Permintaan ditolak.';
        throw ServerRejectedException(response.statusCode, msg.toString());
      }

      final accessToken = body['access_token'] as String?;
      final user = body['user'] as Map<String, dynamic>?;
      final userId = user?['id'] as String?;

      if (accessToken == null || accessToken.isEmpty) {
        throw ServerRejectedException(
          response.statusCode,
          'Akun dibuat, silakan masuk (atau matikan Confirm Email di Supabase).',
        );
      }

      await _storage.write(key: _tokenKey, value: accessToken);
      if (userId != null) {
        await _storage.write(key: _userIdKey, value: userId);
      }
      await _storage.write(key: _emailKey, value: email.trim());
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw NetworkException('Koneksi habis waktu. Server tidak merespons.');
    } on http.ClientException {
      throw NetworkException('Gagal terhubung ke server.');
    }
  }

  /// Hapus token saat logout
  Future<void> signOut() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _emailKey);
  }
}