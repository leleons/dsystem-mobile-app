import 'package:dsystem_mobile/app_container.dart';
import 'package:dsystem_mobile/core/api/api_config.dart';
import 'package:dsystem_mobile/core/api/http_client.dart';
import 'package:dsystem_mobile/core/api/live_http_client.dart';
import 'package:dsystem_mobile/core/auth/access_token.dart';
import 'package:dsystem_mobile/core/auth/token_store.dart';
import 'package:dsystem_mobile/core/errors.dart';
import 'package:dsystem_mobile/data/models/customer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  test('login rejects invalid credentials without storing a token', () async {
    final app = AppContainer.testing(
      clock: () => DateTime(2026, 12, 22, 10),
    );
    await app.erp.load();
    await expectLater(
      app.session.login(
        email: 'gerente@alfacomercial.com.br',
        password: '123',
        companyId: 'ALFA',
      ),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(app.tokens.hasToken, isFalse);
    expect(app.session.isLoggedIn, isFalse);
  });

  test('login issues a bearer token that is never stringified', () async {
    final app = AppContainer.testing(
      clock: () => DateTime(2026, 12, 22, 10),
    );
    await app.erp.load();
    await app.session.login(
      email: 'gerente@alfacomercial.com.br',
      password: 'demo123',
      companyId: 'ALFA',
    );
    expect(app.tokens.hasToken, isTrue);
    expect(app.tokens.bearer, startsWith('mock.'));
    expect(app.tokens.toString(), isNot(contains(app.tokens.bearer)));
    expect(
      AccessToken(
        value: app.tokens.bearer!,
        expiresAt: DateTime(2026, 12, 23),
      ).toString(),
      'AccessToken(*)',
    );
    expect(app.tokens.toString(), isNot(contains(app.tokens.bearer)));
  });

  test('GET customers without token returns 401', () async {
    final app = AppContainer.testing(
      clock: () => DateTime(2026, 12, 22, 10),
    );
    await app.erp.load();
    final response = await app.erp.http.get(ApiEndpoints.customers);
    expect(response.statusCode, 401);
  });

  test('CRUD verbs over mock HTTP after auth', () async {
    final app = AppContainer.testing(
      clock: () => DateTime(2026, 12, 22, 10),
    );
    await app.erp.load();
    await app.session.login(
      email: 'gerente@alfacomercial.com.br',
      password: 'demo123',
      companyId: 'ALFA',
    );

    final listed = await app.erp.http.get(ApiEndpoints.customers);
    expect(listed.isOk, isTrue);
    expect(listed.data, isA<List>());

    final created = await app.erp.customersRepo.create(
      Customer(
        id: 'c-http',
        name: 'HTTP Ltda',
        tradeName: 'HTTP',
        document: '11144477735',
        email: 'http@ex.com',
        phone: '11911112222',
        city: 'Campinas',
        state: 'SP',
        segment: 'TI',
        status: CustomerStatus.active,
        creditLimit: 1000,
        openBalance: 0,
        since: DateTime(2026, 12, 22),
      ),
    );
    expect(created.tradeName, 'HTTP');

    final updated = await app.erp.customersRepo.update(
      created.copyWith(tradeName: 'HTTP Plus'),
    );
    expect(updated.tradeName, 'HTTP Plus');

    await app.erp.customersRepo.delete(created.id);
    final missing = await app.erp.http.get(ApiEndpoints.customer(created.id));
    expect(missing.statusCode, 404);

    await app.erp.syncWithRemote();
    expect(app.erp.customerById(created.id), isNull);
  });

  test('centralized mapper turns 500 into ApiException', () {
    expect(
      () => throwIfNotOk(const ApiResponse(statusCode: 500, data: {})),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
  });

  test('error mapper does not surface tokens or raw bodies', () {
    expect(
      () => throwIfNotOk(
        const ApiResponse(statusCode: 401, data: 'Bearer mock.deadbeef12'),
      ),
      throwsA(
        isA<UnauthorizedException>().having(
          (error) => error.message,
          'message',
          allOf(
            isNot(contains('mock.deadbeef12')),
            isNot(contains('Bearer')),
          ),
        ),
      ),
    );
    expect(
      () => throwIfNotOk(
        const ApiResponse(
          statusCode: 400,
          data: {'message': 'falhou com mock.abc123dead'},
        ),
      ),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          isNot(contains('mock.abc123dead')),
        ),
      ),
    );
  });

  test('live client refuses cleartext HTTP', () async {
    final client = LiveHttpClient(
      config: const ApiConfig(
        useMock: false,
        baseUrl: 'http://erp.invalid/api',
      ),
      tokenStore: TokenStore(),
    );
    await expectLater(client.get('/x'), throwsA(isA<NetworkException>()));
  });
}
