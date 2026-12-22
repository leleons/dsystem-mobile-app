import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/persistence/local_persistence.dart';
import '../data/repositories/auth_repository.dart';
import 'auth/token_store.dart';
import 'errors.dart';
import 'session.dart';

export 'session.dart';

class SessionController extends ChangeNotifier {
  SessionController({
    required this.auth,
    required this.tokens,
    required this.persistence,
  });

  static const hintKey = 'dsystem.session.hint.v1';

  final AuthRepository auth;
  final TokenStore tokens;
  final LocalPersistence persistence;

  Session? _session;
  String? lastEmail;
  String? lastCompanyId;
  bool _busy = false;
  String? _error;

  Session? get session => _session;
  bool get isLoggedIn => _session != null && tokens.hasToken;
  bool get busy => _busy;
  String? get error => _error;

  Future<void> restoreHint() async {
    await persistence.init();
    final raw = await persistence.read(hintKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      lastEmail = json['email'] as String?;
      lastCompanyId = json['companyId'] as String?;
      notifyListeners();
    } catch (_) {
      await persistence.delete(hintKey);
    }
  }

  Future<void> login({
    required String email,
    required String password,
    required String companyId,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await auth.login(
        email: email,
        password: password,
        companyId: companyId,
      );
      tokens.save(result.token);
      _session = result.session;
      lastEmail = result.session.email;
      lastCompanyId = result.session.companyId;
      await _saveHint();
    } catch (error) {
      tokens.clear();
      _session = null;
      _error = error is ErpException
          ? error.message
          : 'Não foi possível autenticar. Tente novamente.';
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_session == null && !tokens.hasToken) return;
    tokens.clear();
    _session = null;
    notifyListeners();
    try {
      await auth.logout();
    } catch (_) {
      // logout local segue mesmo se a API falhar
    }
  }

  Future<void> _saveHint() async {
    await persistence.write(
      hintKey,
      jsonEncode({
        'email': lastEmail,
        'companyId': lastCompanyId,
      }),
    );
  }
}
