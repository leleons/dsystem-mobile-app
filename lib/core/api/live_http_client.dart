import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../auth/token_store.dart';
import '../errors.dart';
import 'api_config.dart';
import 'http_client.dart';

/// Real HTTP adapter. Unused while [ApiConfig.useMock] is true.
/// Point [ApiConfig.baseUrl] at DSystem ERP and remap [ApiEndpoints] later.
class LiveHttpClient implements AppHttpClient {
  LiveHttpClient({
    required this.config,
    required this.tokenStore,
    http.Client? inner,
    this.onUnauthorized,
  }) : _inner = inner ?? http.Client();

  final ApiConfig config;
  final TokenStore tokenStore;
  final http.Client _inner;
  final void Function()? onUnauthorized;

  @override
  Future<ApiResponse> get(String path) => _send('GET', path);

  @override
  Future<ApiResponse> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  @override
  Future<ApiResponse> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  @override
  Future<ApiResponse> delete(String path) => _send('DELETE', path);

  Future<ApiResponse> _send(String method, String path, {Object? body}) async {
    final uri = Uri.parse('${config.baseUrl}$path');
    final headers = jsonHeaders(token: tokenStore.bearer);
    final encoded = body == null ? null : jsonEncode(body);
    try {
      final request = http.Request(method, uri)
        ..headers.addAll(headers)
        ..body = encoded ?? '';
      final streamed = await _inner.send(request);
      final raw = await http.Response.fromStream(streamed);
      final data = _decode(raw.body);
      final response = ApiResponse(statusCode: raw.statusCode, data: data);
      if (response.statusCode == 401 &&
          path != ApiEndpoints.authLogin &&
          path != ApiEndpoints.authLogout) {
        tokenStore.clear();
        onUnauthorized?.call();
      }
      return response;
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  dynamic _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }
}
