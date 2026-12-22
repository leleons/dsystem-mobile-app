import 'core/api/api_config.dart';
import 'core/api/http_client.dart';
import 'core/api/live_http_client.dart';
import 'core/api/mock_erp_backend.dart';
import 'core/api/mock_http_client.dart';
import 'core/auth/token_store.dart';
import 'core/session_controller.dart';
import 'data/persistence/local_persistence.dart';
import 'data/repositories/auth_repository.dart';
import 'data/services/erp_controller.dart';

class AppContainer {
  AppContainer({
    required this.session,
    required this.erp,
    required this.tokens,
    this.backend,
  });

  final SessionController session;
  final ErpController erp;
  final TokenStore tokens;
  final MockErpBackend? backend;

  static AppContainer testing({
    LocalPersistence? persistence,
    DateTime Function()? clock,
  }) {
    return assemble(
      persistence: persistence ?? MemoryPersistence(),
      clock: clock ?? DateTime.now,
      config: const ApiConfig(useMock: true, latency: Duration.zero),
    );
  }

  static AppContainer production({ApiConfig config = ApiConfig.current}) {
    return assemble(
      persistence: SharedPrefsPersistence(),
      clock: DateTime.now,
      config: config,
    );
  }

  static AppContainer assemble({
    required LocalPersistence persistence,
    required DateTime Function() clock,
    required ApiConfig config,
  }) {
    final tokens = TokenStore();
    final backend = MockErpBackend(clock: clock);
    late final SessionController session;
    final http = _httpClient(
      config: config,
      tokens: tokens,
      backend: backend,
      onUnauthorized: () {
        session.logout();
      },
    );
    session = SessionController(
      auth: AuthRepository(http, clock: clock),
      tokens: tokens,
      persistence: persistence,
    );
    final erp = ErpController(
      http: http,
      persistence: persistence,
      clock: clock,
      seedMock: config.useMock ? backend.loadSnapshot : null,
      onUnauthorized: () {
        session.logout();
      },
    );
    return AppContainer(
      session: session,
      erp: erp,
      tokens: tokens,
      backend: config.useMock ? backend : null,
    );
  }
}

AppHttpClient _httpClient({
  required ApiConfig config,
  required TokenStore tokens,
  required MockErpBackend backend,
  void Function()? onUnauthorized,
}) {
  if (config.useMock) {
    return MockHttpClient(
      backend: backend,
      tokenStore: tokens,
      latency: config.latency,
      onUnauthorized: onUnauthorized,
    );
  }
  return LiveHttpClient(
    config: config,
    tokenStore: tokens,
    onUnauthorized: onUnauthorized,
  );
}
