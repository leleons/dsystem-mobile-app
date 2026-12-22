/// Config HTTP. Com [useMock] o app usa o backend em memória.
class ApiConfig {
  const ApiConfig({
    this.useMock = true,
    this.baseUrl = 'https://erp.invalid/api',
    this.latency = const Duration(milliseconds: 160),
  });

  /// `true` = mock local. Só desliga com URL real.
  final bool useMock;

  /// Host do ERP. `erp.invalid` não resolve de propósito.
  final String baseUrl;

  /// Delay artificial do mock.
  final Duration latency;

  static const current = ApiConfig();
}

/// Paths do mock. Trocar quando a API do DSystem existir.
abstract final class ApiEndpoints {
  static const authLogin = '/mock/v1/auth/login';
  static const authLogout = '/mock/v1/auth/logout';
  static const snapshot = '/mock/v1/snapshot';
  static const customers = '/mock/v1/customers';
  static const products = '/mock/v1/products';
  static const sales = '/mock/v1/sales';
  static const finance = '/mock/v1/finance';

  static String customer(String id) => '$customers/$id';
  static String product(String id) => '$products/$id';
  static String sale(String id) => '$sales/$id';
  static String financeEntry(String id) => '$finance/$id';
}
