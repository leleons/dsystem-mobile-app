import '../errors.dart';

class ApiResponse {
  const ApiResponse({required this.statusCode, this.data});

  final int statusCode;
  final dynamic data;

  bool get isOk => statusCode >= 200 && statusCode < 300;
}

/// App-facing HTTP port. [MockHttpClient] is the default; [LiveHttpClient]
/// is the swap-in for a future DSystem ERP host.
abstract class AppHttpClient {
  Future<ApiResponse> get(String path);
  Future<ApiResponse> post(String path, {Object? body});
  Future<ApiResponse> put(String path, {Object? body});
  Future<ApiResponse> delete(String path);
}

Map<String, String> jsonHeaders({String? token}) {
  return {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
  };
}

void throwIfNotOk(ApiResponse response) {
  if (response.isOk) return;
  throw ApiException.fromStatus(response.statusCode, response.data);
}
