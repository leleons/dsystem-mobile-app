import '../auth/token_store.dart';
import 'api_config.dart';
import 'http_client.dart';
import 'mock_erp_backend.dart';

class MockHttpClient implements AppHttpClient {
  MockHttpClient({
    required this.backend,
    required this.tokenStore,
    this.latency = Duration.zero,
    this.onUnauthorized,
  });

  final MockErpBackend backend;
  final TokenStore tokenStore;
  final Duration latency;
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
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    final response = backend.handle(
      method: method,
      path: path,
      headers: jsonHeaders(token: tokenStore.bearer),
      body: body,
    );
    if (response.statusCode == 401 &&
        path != ApiEndpoints.authLogin &&
        path != ApiEndpoints.authLogout) {
      tokenStore.clear();
      onUnauthorized?.call();
    }
    return response;
  }
}
