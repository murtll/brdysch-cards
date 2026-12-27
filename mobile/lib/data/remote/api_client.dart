import 'dart:convert';

import 'package:http/http.dart' as http;

import 'http_client/http_client.dart';

class ApiException implements Exception {
  ApiException(this.code, this.message, {this.status = 0});

  final String code;
  final String message;
  final int status;

  @override
  String toString() => message;
}

class BrdyschUser {
  const BrdyschUser({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.theme = 'light',
  });

  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final String theme;

  factory BrdyschUser.fromJson(Map<String, dynamic> json) {
    return BrdyschUser(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      theme: (json['theme'] as String?) ?? 'light',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'avatarUrl': avatarUrl,
        'theme': theme,
      };
}

class AuthSessionResult {
  const AuthSessionResult({required this.user, required this.token});

  final BrdyschUser user;
  final String token;
}

class BrdyschApiClient {
  BrdyschApiClient({
    required this.idBaseUrl,
    required this.appBaseUrl,
    http.Client? httpClient,
  }) : _http = httpClient ?? createPlatformHttpClient();

  String idBaseUrl;
  String appBaseUrl;
  final http.Client _http;

  Uri _uri(String base, String path) {
    final normalized = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return Uri.parse('$normalized$path');
  }

  Map<String, String> _headers({String? token, bool json = true}) {
    final map = <String, String>{};
    if (json) map['Content-Type'] = 'application/json';
    if (token != null && token.isNotEmpty) map['Authorization'] = 'Bearer $token';
    return map;
  }

  dynamic _decodeResponse(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      return jsonDecode(res.body);
    }
    try {
      final parsed = jsonDecode(res.body) as Map<String, dynamic>;
      final err = parsed['error'] as Map<String, dynamic>?;
      if (err != null) {
        throw ApiException(
          (err['code'] as String?) ?? 'internal_error',
          (err['message'] as String?) ?? 'Request failed',
          status: res.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
    }
    throw ApiException('http_${res.statusCode}', 'Request failed (${res.statusCode})', status: res.statusCode);
  }

  Future<AuthSessionResult> loginWithPassword(String email, String password) async {
    final res = await _http
        .post(
          _uri(idBaseUrl, '/api/auth/token/login'),
          headers: _headers(),
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    final body = _decodeResponse(res) as Map<String, dynamic>;
    return AuthSessionResult(
      user: BrdyschUser.fromJson(body['user'] as Map<String, dynamic>),
      token: body['token'] as String,
    );
  }

  Future<void> register(String email, String name, String password) async {
    final res = await _http
        .post(
          _uri(idBaseUrl, '/api/auth/token/register'),
          headers: _headers(),
          body: jsonEncode({'email': email, 'name': name, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    _decodeResponse(res);
  }

  Future<AuthSessionResult> verifyEmail(String email, String code) async {
    final res = await _http
        .post(
          _uri(idBaseUrl, '/api/auth/token/verify-email'),
          headers: _headers(),
          body: jsonEncode({'email': email, 'code': code}),
        )
        .timeout(const Duration(seconds: 15));
    final body = _decodeResponse(res) as Map<String, dynamic>;
    return AuthSessionResult(
      user: BrdyschUser.fromJson(body['user'] as Map<String, dynamic>),
      token: body['token'] as String,
    );
  }

  Future<void> resendVerification(String email) async {
    final res = await _http
        .post(
          _uri(idBaseUrl, '/api/auth/token/resend-verification'),
          headers: _headers(),
          body: jsonEncode({'email': email}),
        )
        .timeout(const Duration(seconds: 15));
    _decodeResponse(res);
  }

  Future<AuthSessionResult> loginWithGoogleIdToken(String idToken) async {
    final res = await _http
        .post(
          _uri(idBaseUrl, '/api/auth/token/google'),
          headers: _headers(),
          body: jsonEncode({'idToken': idToken}),
        )
        .timeout(const Duration(seconds: 15));
    final body = _decodeResponse(res) as Map<String, dynamic>;
    return AuthSessionResult(
      user: BrdyschUser.fromJson(body['user'] as Map<String, dynamic>),
      token: body['token'] as String,
    );
  }

  Future<BrdyschUser> fetchMe(String token) async {
    final res = await _http
        .get(_uri(idBaseUrl, '/api/auth/token/me'), headers: _headers(token: token, json: false))
        .timeout(const Duration(seconds: 10));
    final body = _decodeResponse(res) as Map<String, dynamic>;
    return BrdyschUser.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<void> logout(String token) async {
    await _http
        .post(_uri(idBaseUrl, '/api/auth/token/logout'), headers: _headers(token: token, json: false))
        .timeout(const Duration(seconds: 10))
        .catchError((_) => http.Response('', 204));
  }

  Future<BrdyschUser> fetchSessionMe() async {
    final res = await _http
        .get(_uri(appBaseUrl, '/api/auth/me'), headers: _headers(json: false))
        .timeout(const Duration(seconds: 10));
    final body = _decodeResponse(res) as Map<String, dynamic>;
    return BrdyschUser.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<void> logoutCookieSession() async {
    await _http
        .post(_uri(appBaseUrl, '/api/auth/logout'), headers: _headers(json: false))
        .timeout(const Duration(seconds: 10))
        .catchError((_) => http.Response('', 204));
  }

  Future<int> pushSync(String? token, Map<String, dynamic> payload) async {
    final res = await _http
        .post(
          _uri(appBaseUrl, '/api/sync/push'),
          headers: _headers(token: token),
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 20));
    final body = _decodeResponse(res) as Map<String, dynamic>;
    return (body['serverTime'] as num).toInt();
  }

  Future<Map<String, dynamic>> pullSync(String? token, int sinceMs) async {
    final res = await _http
        .get(
          _uri(appBaseUrl, '/api/sync/pull?since=$sinceMs'),
          headers: _headers(token: token, json: false),
        )
        .timeout(const Duration(seconds: 20));
    return _decodeResponse(res) as Map<String, dynamic>;
  }

  Future<BrdyschUser> updateTheme(String? token, String theme) async {
    final res = await _http
        .patch(
          _uri(appBaseUrl, '/api/account/theme'),
          headers: _headers(token: token),
          body: jsonEncode({'theme': theme}),
        )
        .timeout(const Duration(seconds: 10));
    final body = _decodeResponse(res) as Map<String, dynamic>;
    return BrdyschUser.fromJson(body['user'] as Map<String, dynamic>);
  }
}
