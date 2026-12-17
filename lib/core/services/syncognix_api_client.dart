import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

  static const _sessionKey = 'syncognix_session_v2';
  final FlutterSecureStorage _storage;
  final http.Client _http;
  SyncognixApiClient(
      {http.Client? client,
      FlutterSecureStorage storage = const FlutterSecureStorage()})
      : _storage = storage,
        _http = client ?? http.Client();
  String? _token;
  SyncognixUser? _currentUser;

  String? get token => _token;
  SyncognixUser? get currentUser => _currentUser;
  bool get isAuthenticated =>
      _token != null && _token!.isNotEmpty && _currentUser != null;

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
      final encoded = await _storage.read(key: _sessionKey);
      final legacyToken = prefs.getString(_tokenKey);
      final legacyProfile = prefs.getString(_userKey);
      if (encoded == null && (legacyToken == null || legacyProfile == null)) {
        if (legacyToken != null || legacyProfile != null) {
          await _removeLegacy(prefs);
        }
        return;
      }
      final data = encoded == null
          ? {'token': legacyToken, 'user': jsonDecode(legacyProfile!)}
          : jsonDecode(encoded) as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = SyncognixUser.fromMap(data['user'] as Map<String, dynamic>);
      if (token.isEmpty || user.id.isEmpty) {
        await clearSession();
        return;
      }
      if (encoded == null) await _persist(token, user);
      if (legacyToken != null || legacyProfile != null) {
        await _removeLegacy(prefs);
      }
      _token = token;
      _currentUser = user;
    } on FormatException {
      await clearSession();
    } on TypeError {
      await clearSession();
    } catch (_) {
      // Never expose credentials in diagnostic logs or fall back to plaintext.
      if (kDebugMode) debugPrint('Saved sign-in unavailable.');
    }
  }

  Future<void> _persist(String token, SyncognixUser user) => _storage.write(
        key: _sessionKey,
        value: jsonEncode({'token': token, 'user': user.toMap()}),
      );

  Future<void> _removeLegacy(SharedPreferences prefs) async {
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<void> saveSession(String token, SyncognixUser user) async {
    if (token.isEmpty || user.id.isEmpty) {
      throw const ApiException(500, 'Invalid session. Please sign in again.');
    }
    await _persist(token, user);
    await _removeLegacy(await SharedPreferences.getInstance());
    _token = token;
    _currentUser = user;
  }

  Future<void> updateCachedUser(SyncognixUser user) async {
    final token = _token;
    if (token == null || _currentUser?.id != user.id) return;
    await _persist(token, user);
    if (_token == token) _currentUser = user;
  }

  Future<void> clearSession() async {
    _token = null;
    _currentUser = null;
    await _removeLegacy(await SharedPreferences.getInstance());
    await _storage.delete(key: _sessionKey);
  }

  Map<String, dynamic> _parseResponse(http.Response res) {
    final success = res.statusCode >= 200 && res.statusCode < 300;
    Map<String, dynamic>? parsed;
    if (res.bodyBytes.isNotEmpty) {
      try {
        final value = jsonDecode(utf8.decode(res.bodyBytes));
        if (value is Map<String, dynamic>) parsed = value;
      } on FormatException {/* A gateway may return HTML. */}
    }
    if (success && res.statusCode == 204) return {};
    if (success && parsed == null) {
      throw const ApiException(
          502, 'Unexpected server response. Please try again.');
    }
    final body = parsed ?? <String, dynamic>{};
    if (success &&
        body['ok'] != false &&
        body['success'] != false &&
        body['error'] == null) {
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

  Future<Map<String, dynamic>> deleteJson(String path,
      {bool auth = true}) async {
    final res = await _http
        .delete(_uri(path), headers: _headers(json: false, auth: auth))
        .timeout(_timeout);
    return _parseResponse(res);
  }

  Future<Map<String, dynamic>> uploadMultipart(
    String path, {
    required Stream<List<int>> stream,
    required int length,
    required String filename,
    String fieldName = 'file',
  }) async {
    final request = http.MultipartRequest('POST', _uri(path));
    request.headers.addAll(_headers(json: false, auth: true));
    request.files.add(
      http.MultipartFile(fieldName, stream, length, filename: filename),
    );
    final streamed =
        await _http.send(request).timeout(const Duration(seconds: 45));
    final res = await http.Response.fromStream(streamed).timeout(_timeout);
    return _parseResponse(res);
  }

  static const _pulseKey = 'syncpulse_guest';
  Future<Map<String, dynamic>> pulse(
      String path, Map<String, dynamic> body) async {
    final authenticated = isAuthenticated;
    String? guest;
    if (!authenticated && (path == '/history' || body['chat'] != null)) {
      try {
        guest = await _storage.read(key: _pulseKey);
      } catch (_) {}
    }
    final res = await _http
        .post(Uri.parse('${AppConfig.syncPulseApiUrl}$path'),
            headers: {
              ..._headers(),
              'Origin': Uri.parse(AppConfig.siteBaseUrl).origin,
              if (!authenticated && guest != null) 'Cookie': 'sp_guest=$guest',
            },
            body: jsonEncode(body))
        .timeout(const Duration(seconds: 20));
    final token = RegExp(r'sp_guest=([0-9a-f]{64})')
        .firstMatch(res.headers['set-cookie'] ?? '')
        ?.group(1);
    if (!authenticated && token != null) {
      await _storage.write(key: _pulseKey, value: token);
    }
    return _parseResponse(res);
  }

  Future<Stream<List<int>>> pulseSpeech(
      String text, String proof, String persona, Future<void> cancelled) async {
    final request = http.AbortableRequest(
        'POST', Uri.parse('${AppConfig.syncPulseApiUrl}/voice'),
        abortTrigger: cancelled);
    request.headers.addAll({
      ..._headers(auth: false),
      'Origin': Uri.parse(AppConfig.siteBaseUrl).origin
    });
    request.body = jsonEncode(
        {'action': 'speak', 'text': text, 'proof': proof, 'persona': persona});
    final res = await _http.send(request).timeout(const Duration(seconds: 16));
    if (res.statusCode != 200 ||
        !(res.headers['content-type'] ?? '').startsWith('audio/')) {
      await res.stream.listen(null).cancel();
      throw const ApiException(503, 'Voice unavailable');
    }
    return res.stream.timeout(const Duration(seconds: 12));
  }

  Future<Map<String, dynamic>> askSyncPulse(
          {required String message,
          List<Map<String, String>> history = const [],
          Map<String, dynamic>? chat}) =>
      pulse('', {
        'message': message,
        'history': history,
        if (chat != null) 'chat': chat
      });
}
