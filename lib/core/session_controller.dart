import 'package:flutter/foundation.dart';

import 'session.dart';

export 'session.dart';

class SessionController extends ChangeNotifier {
  Session? _session;

  Session? get session => _session;
  bool get isLoggedIn => _session != null;

  void login({required String email, required String companyId}) {
    _session = Session(
      email: email.trim(),
      companyId: companyId.trim(),
      companyName: 'Alfa Comercial Ltda',
    );
    notifyListeners();
  }

  void logout() {
    _session = null;
    notifyListeners();
  }
}
