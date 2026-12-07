import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final String? code;

  const ApiException(this.statusCode, this.message, {this.code});

  @override
  String toString() => message;
}

class SyncognixUser {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String companyName;
  final String? phone;
  final String role;
  final String? organizationId;

  const SyncognixUser({
    required this.id,
    required this.email,
    this.firstName = '',
    this.lastName = '',
    this.companyName = '',
    this.phone,
    this.role = 'client',
    this.organizationId,
  });

  Map<String, dynamic> get userMetadata => {
        'first_name': firstName,
        'last_name': lastName,
        'company_name': companyName,
      };

  factory SyncognixUser.fromMap(Map<String, dynamic> m) => SyncognixUser(
        id: m['id']?.toString() ?? '',
        email: m['email']?.toString() ?? '',
        firstName: m['first_name']?.toString() ?? '',
        lastName: m['last_name']?.toString() ?? '',
        companyName: m['company_name']?.toString() ?? '',
        phone: m['phone']?.toString(),
        role: m['role']?.toString() ?? 'client',
        organizationId: m['organization_id']?.toString(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'company_name': companyName,
        'phone': phone,
        'role': role,
        'organization_id': organizationId,
      };
}

/// HTTPS Bearer-token client for Syncognix's Hostinger MySQL + Better Auth API.
class SyncognixApiClient {
  static const _tokenKey = 'syncognix_bearer_token';
  static const _userKey = 'syncognix_cached_user';
  static const _timeout = Duration(seconds: 20);

  final http.Client _http = http.Client();
  String? _token;
  SyncognixUser? _currentUser;

  String? get token => _token;
  SyncognixUser? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty && _currentUser != null;

  Uri _uri(String path) {
    final base = AppConfig.apiBaseUrl.endsWith('/')
        ? AppConfig.apiBaseUrl.substring(0, AppConfig.apiBaseUrl.length - 1)
        : AppConfig.apiBaseUrl;
    final clean = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$clean');
  }

  Map<String, String> _headers({bool json = true, bool auth = true}) => {
        'Accept': 'application/json',
        if (json) 'Content-Type': 'application/json',
        if (auth && _token != null && _token!.isNotEmpty)
          'Authorization': 'Bearer $_token',
      };

  Future<void> loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_tokenKey);
      final savedUserJson = prefs.getString(_userKey);
      if (savedToken != null && savedToken.isNotEmpty && savedUserJson != null) {
        final map = jsonDecode(savedUserJson) as Map<String, dynamic>;
        _token = savedToken;
        _currentUser = SyncognixUser.fromMap(map);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Syncognix API] Could not load cached session: $e');
      }
    }
  }

  Future<void> saveSession(String token, SyncognixUser user) async {
    _token = token;
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toMap()));
  }

  Future<void> updateCachedUser(SyncognixUser user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toMap()));
  }

  Future<void> clearSession() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Map<String, dynamic> _parseResponse(http.Response res) {
    Map<String, dynamic> body = {};
    if (res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        }
      } catch (_) {}
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body;
    }

    final msg = body['error']?.toString() ??
        body['message']?.toString() ??
        'Request failed (${res.statusCode}). Please try again.';
    throw ApiException(
      res.statusCode,
      msg,
      code: body['code']?.toString(),
    );
  }

  Future<Map<String, dynamic>> getJson(String path, {bool auth = true}) async {
    final res = await _http
        .get(_uri(path), headers: _headers(json: false, auth: auth))
        .timeout(_timeout);
    return _parseResponse(res);
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    final res = await _http
        .post(
          _uri(path),
          headers: _headers(json: true, auth: auth),
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    return _parseResponse(res);
  }

  Future<Map<String, dynamic>> patchJson(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    final res = await _http
        .patch(
          _uri(path),
          headers: _headers(json: true, auth: auth),
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    return _parseResponse(res);
  }

  Future<Map<String, dynamic>> deleteJson(String path, {bool auth = true}) async {
    final res = await _http
        .delete(_uri(path), headers: _headers(json: false, auth: auth))
        .timeout(_timeout);
    return _parseResponse(res);
  }

  Future<Map<String, dynamic>> uploadMultipartBytes(
    String path, {
    required Uint8List bytes,
    required String filename,
    String fieldName = 'file',
  }) async {
    final request = http.MultipartRequest('POST', _uri(path));
    request.headers.addAll(_headers(json: false, auth: true));
    request.files.add(
      http.MultipartFile.fromBytes(fieldName, bytes, filename: filename),
    );
    final streamed = await _http.send(request).timeout(const Duration(seconds: 45));
    final res = await http.Response.fromStream(streamed);
    return _parseResponse(res);
  }

  /// Calls the live LLM-powered SyncPulse AI endpoint on syncognix.com.
  Future<Map<String, dynamic>> askSyncPulse({
    required String message,
    List<Map<String, String>> history = const [],
  }) async {
    final res = await _http
        .post(
          Uri.parse(AppConfig.syncPulseApiUrl),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'message': message, 'history': history}),
        )
        .timeout(const Duration(seconds: 12));
    return _parseResponse(res);
  }
}
