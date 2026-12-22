/// Transport settings for the complementary ERP client.
///
/// **Mock vs future DSystem ERP**
/// The paths in [ApiEndpoints] are a *local simulated contract*. They are not
/// DSystem ERP URLs and must not be treated as a real integration. When the
/// ERP API exists, set [useMock] to `false`, point [baseUrl] at the real host,
/// and remap [ApiEndpoints] to the official resources — no UI rewrite required.
class ApiConfig {
  const ApiConfig({
    this.useMock = true,
    this.baseUrl = 'https://erp.invalid/api',
    this.latency = const Duration(milliseconds: 160),
  });

  /// Default: in-process mock HTTP. Flip to `false` only with a real base URL.
  final bool useMock;

  /// Placeholder host (`erp.invalid`) so the live client cannot hit a real ERP.
  final String baseUrl;

  /// Simulated network delay used only by [MockHttpClient].
  final Duration latency;

  static const current = ApiConfig();
}

/// Simulated REST paths. Replace these 1:1 when wiring DSystem ERP.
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
