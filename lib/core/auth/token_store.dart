import 'access_token.dart';

/// Token só em memória. Não vai pra disco, log nem UI.
class TokenStore {
  AccessToken? _token;

  AccessToken? get current => _token;
  String? get bearer => _token?.value;
  bool get hasToken => _token != null && !_token!.isExpired();

  void save(AccessToken token) => _token = token;

  void clear() => _token = null;

  @override
  String toString() => hasToken ? 'TokenStore(present)' : 'TokenStore(empty)';
}
