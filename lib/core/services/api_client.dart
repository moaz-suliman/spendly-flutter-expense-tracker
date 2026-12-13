import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:spendly/core/services/app_config.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/core/services/secure_storage_service.dart';

/// Single HTTP entry point for Supabase (Auth and PostgREST).
/// Services pass a path such as '/rest/v1/transactions'.
class ApiClient {
  ApiClient({
    required http.Client httpClient,
    required SecureStorageService storage,
  })  : _http = httpClient,
        _storage = storage;

  static const Duration _timeout = Duration(seconds: 20);

  final http.Client _http;
  final SecureStorageService _storage;
  final StreamController<void> _sessionExpired =
      StreamController<void>.broadcast();

  /// Shared by all concurrent requests so only one refresh runs at a time.
  Future<bool>? _refreshing;

  /// Fires when the session is invalid and the user must sign in again.
  Stream<void> get onSessionExpired => _sessionExpired.stream;

  /// [query] values can be a String or a List<String> (repeated keys,
  /// e.g. two filters on the same column).
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool authenticated = true,
  }) {
    return _send('GET', path,
        query: query, headers: headers, authenticated: authenticated);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool authenticated = true,
  }) {
    return _send('POST', path,
        body: body, query: query, headers: headers, authenticated: authenticated);
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool authenticated = true,
  }) {
    return _send('PATCH', path,
        body: body, query: query, headers: headers, authenticated: authenticated);
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool authenticated = true,
  }) {
    return _send('PUT', path,
        body: body, query: query, headers: headers, authenticated: authenticated);
  }

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool authenticated = true,
  }) {
    return _send('DELETE', path,
        query: query, headers: headers, authenticated: authenticated);
  }

  // ── Core ──────────────────────────────────────────────────────

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    required bool authenticated,
  }) async {
    http.Response response = await _execute(
      method, path, body, query, headers, authenticated,
    );

    if (response.statusCode == 401 && authenticated) {
      final bool refreshed = await _refreshSession();
      if (!refreshed) {
        await _expireSession();
        throw const UnauthorizedException();
      }
      // One retry only: a second 401 ends the session (no refresh loop).
      response = await _execute(
        method, path, body, query, headers, authenticated,
      );
      if (response.statusCode == 401) {
        await _expireSession();
        throw const UnauthorizedException();
      }
    }

    return _parse(response);
  }

  Future<http.Response> _execute(
    String method,
    String path,
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? extraHeaders,
    bool authenticated,
  ) async {
    final Uri uri = Uri.parse('${AppConfig.supabaseUrl}$path').replace(
      queryParameters: (query == null || query.isEmpty) ? null : query,
    );
    final Map<String, String> headers = await _buildHeaders(
      method, authenticated, extraHeaders,
    );

    return _guardNetwork(() async {
      final http.Request request = http.Request(method, uri)
        ..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final http.StreamedResponse streamed =
          await _http.send(request).timeout(_timeout);
      return http.Response.fromStream(streamed).timeout(_timeout);
    });
  }

  Future<Map<String, String>> _buildHeaders(
    String method,
    bool authenticated,
    Map<String, String>? extra,
  ) async {
    final String? token =
        authenticated ? await _storage.readAccessToken() : null;
    return <String, String>{
      'apikey': AppConfig.supabaseAnonKey,
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // Ask PostgREST to return the saved row.
      if (method == 'POST' || method == 'PATCH') 'Prefer': 'return=representation',
      ...?extra,
    };
  }

  // ── Responses ─────────────────────────────────────────────────

  dynamic _parse(http.Response response) {
    final int status = response.statusCode;
    final bool success = status >= 200 && status < 300;
    // Decode bytes as UTF-8 explicitly (response.body may assume latin1).
    final String text = utf8.decode(response.bodyBytes);

    dynamic decoded;
    if (text.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(text);
      } on FormatException {
        if (success) {
          throw ServerException('Unexpected server response.', statusCode: status);
        }
      }
    }

    if (success) return decoded;

    final String message = _extractMessage(decoded) ??
        (status >= 500
            ? 'Server error. Please try again later.'
            : 'Request failed ($status).');

    if (status == 401) throw UnauthorizedException(message);
    if (status == 409) throw ConflictException(message);
    throw ServerException(message, statusCode: status);
  }

  String? _extractMessage(dynamic decoded) {
    if (decoded is! Map) return null;
    for (final String key in <String>[
      'error_description',
      'msg',
      'message',
      'error',
    ]) {
      final dynamic value = decoded[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }

  // ── Session refresh ───────────────────────────────────────────

  Future<bool> _refreshSession() {
    return _refreshing ??=
        _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final String? refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    final http.Response response = await _guardNetwork(() {
      return _http
          .post(
            Uri.parse('${AppConfig.supabaseUrl}/auth/v1/token')
                .replace(queryParameters: {'grant_type': 'refresh_token'}),
            headers: {
              'apikey': AppConfig.supabaseAnonKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'refresh_token': refreshToken}),
          )
          .timeout(_timeout);
    });

    // A server error is not proof that the session is invalid.
    if (response.statusCode >= 500) {
      throw const ServerException(
        'Server error. Please try again later.',
      );
    }
    if (response.statusCode != 200) return false;

    try {
      final dynamic json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is! Map) return false;
      final dynamic access = json['access_token'];
      final dynamic refresh = json['refresh_token'];
      if (access is! String || refresh is! String) return false;
      await _storage.saveTokens(accessToken: access, refreshToken: refresh);
      return true;
    } on FormatException {
      return false;
    }
  }

  Future<void> _expireSession() async {
    await _storage.clear();
    if (!_sessionExpired.isClosed) _sessionExpired.add(null);
  }

  // ── Helpers ───────────────────────────────────────────────────

  Future<T> _guardNetwork<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on TimeoutException {
      throw const NetworkException('The request timed out. Please try again.');
    } on SocketException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
  }
}