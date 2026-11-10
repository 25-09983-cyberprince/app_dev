import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Thin JSON-over-HTTP wrapper. Holds the login token in memory.
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  /// Set after login, cleared on sign-out.
  String? token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path) =>
      _send(() => _client.get(Uri.parse('$baseUrl$path'), headers: _headers));

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) => _send(
        () => _client.post(
          Uri.parse('$baseUrl$path'),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        ),
      );

  Future<dynamic> put(String path, [Map<String, dynamic>? body]) => _send(
        () => _client.put(
          Uri.parse('$baseUrl$path'),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        ),
      );

  Future<dynamic> delete(String path) => _send(
        () => _client.delete(
          Uri.parse('$baseUrl$path'),
          headers: _headers,
        ),
      );

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(const Duration(seconds: 15));
      return _parse(res);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } on http.ClientException {
      throw const ApiException('Cannot reach the server. Check your connection.');
    }
  }

  dynamic _parse(http.Response res) {
    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(res.body);
      } catch (_) {
        data = null;
      }
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final message = data is Map && data['error'] is String
        ? data['error'] as String
        : 'Request failed (${res.statusCode}).';
    throw ApiException(message, statusCode: res.statusCode);
  }
}
