import '../../core/api/api_config.dart';
import '../../core/api/http_client.dart';
import '../../core/auth/access_token.dart';
import '../../core/errors.dart';
import '../../core/session.dart';

class AuthResult {
  const AuthResult({required this.session, required this.token});

  final Session session;
  final AccessToken token;

  @override
  String toString() => 'AuthResult(${session.email})';
}

class AuthRepository {
  AuthRepository(this._http, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  final AppHttpClient _http;
  final DateTime Function() clock;

  Future<AuthResult> login({
    required String email,
    required String password,
    required String companyId,
  }) async {
    final response = await _http.post(
      ApiEndpoints.authLogin,
      body: {
        'email': email.trim(),
        'password': password,
        'companyId': companyId.trim(),
      },
    );
    throwIfNotOk(response);
    final data = Map<String, dynamic>.from(response.data as Map);
    final tokenValue = data['accessToken'] as String?;
    if (tokenValue == null || tokenValue.isEmpty) {
      throw ApiException('Resposta de autenticação incompleta.');
    }
    final expiresIn = data['expiresIn'] as int? ?? 28800;
    final user = Map<String, dynamic>.from(data['user'] as Map);
    return AuthResult(
      session: Session.fromJson(user),
      token: AccessToken(
        value: tokenValue,
        expiresAt: clock().add(Duration(seconds: expiresIn)),
      ),
    );
  }

  Future<void> logout() async {
    try {
      final response = await _http.post(ApiEndpoints.authLogout);
      if (!response.isOk && response.statusCode != 401) {
        throwIfNotOk(response);
      }
    } on UnauthorizedException {
      // já estava deslogado
    }
  }
}
