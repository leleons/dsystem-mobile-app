import 'dart:convert';
import 'dart:math';

import '../../data/models/customer.dart';
import '../../data/models/erp_snapshot.dart';
import '../../data/models/financial_entry.dart';
import '../../data/models/product.dart';
import '../../data/models/sale.dart';
import '../auth/access_token.dart';
import 'api_config.dart';
import 'http_client.dart';

/// In-process stand-in for an ERP HTTP API. Not DSystem ERP.
class MockErpBackend {
  MockErpBackend({DateTime Function()? clock, Random? random})
    : clock = clock ?? DateTime.now,
      _random = random ?? Random();

  final DateTime Function() clock;
  final Random _random;
  final Set<String> _tokens = {};

  List<Customer> customers = [];
  List<Product> products = [];
  List<Sale> sales = [];
  List<FinancialEntry> finance = [];

  void hydrate(ErpSnapshot snapshot) {
    customers = [for (final item in snapshot.customers) item];
    products = [for (final item in snapshot.products) item];
    sales = [for (final item in snapshot.sales) item];
    finance = [for (final item in snapshot.finance) item];
  }

  ErpSnapshot get snapshot => ErpSnapshot(
    customers: List.unmodifiable(customers),
    products: List.unmodifiable(products),
    sales: List.unmodifiable(sales),
    finance: List.unmodifiable(finance),
  );

  ApiResponse handle({
    required String method,
    required String path,
    Map<String, String>? headers,
    Object? body,
  }) {
    final verb = method.toUpperCase();
    if (path == ApiEndpoints.authLogin && verb == 'POST') {
      return _login(body);
    }

    final token = _bearer(headers);
    if (token == null || !_tokens.contains(token)) {
      return const ApiResponse(
        statusCode: 401,
        data: {'message': 'Token ausente ou inválido.'},
      );
    }

    if (path == ApiEndpoints.authLogout && verb == 'POST') {
      _tokens.remove(token);
      return const ApiResponse(statusCode: 204);
    }

    if (path == ApiEndpoints.snapshot) {
      if (verb == 'GET') {
        return ApiResponse(statusCode: 200, data: snapshot.toJson());
      }
      if (verb == 'PUT') {
        hydrate(ErpSnapshot.fromJson(_asMap(body)));
        return ApiResponse(statusCode: 200, data: snapshot.toJson());
      }
    }

    return _routeCollection(verb, path, body);
  }

  ApiResponse _routeCollection(String verb, String path, Object? body) {
    if (path == ApiEndpoints.customers) {
      return _collection(
        verb: verb,
        listJson: () => customers.map((e) => e.toJson()).toList(),
        add: () {
          final customer = Customer.fromJson(_asMap(body));
          customers = [...customers, customer];
          return customer.toJson();
        },
      );
    }
    if (path.startsWith('${ApiEndpoints.customers}/')) {
      final id = path.substring(ApiEndpoints.customers.length + 1);
      return _item(
        verb: verb,
        get: () => _byId(customers, id)?.toJson(),
        replace: () {
          final next = Customer.fromJson({..._asMap(body), 'id': id});
          customers = [
            for (final item in customers)
              if (item.id == id) next else item,
          ];
          return next.toJson();
        },
        remove: () => customers = [
          for (final item in customers)
            if (item.id != id) item,
        ],
      );
    }

    if (path == ApiEndpoints.products) {
      return _collection(
        verb: verb,
        listJson: () => products.map((e) => e.toJson()).toList(),
        add: () {
          final product = Product.fromJson(_asMap(body));
          products = [...products, product];
          return product.toJson();
        },
      );
    }
    if (path.startsWith('${ApiEndpoints.products}/')) {
      final id = path.substring(ApiEndpoints.products.length + 1);
      return _item(
        verb: verb,
        get: () => _byId(products, id)?.toJson(),
        replace: () {
          final next = Product.fromJson({..._asMap(body), 'id': id});
          products = [
            for (final item in products)
              if (item.id == id) next else item,
          ];
          return next.toJson();
        },
        remove: () => products = [
          for (final item in products)
            if (item.id != id) item,
        ],
      );
    }

    if (path == ApiEndpoints.sales) {
      return _collection(
        verb: verb,
        listJson: () => sales.map((e) => e.toJson()).toList(),
        add: () {
          final sale = Sale.fromJson(_asMap(body));
          sales = [sale, ...sales];
          return sale.toJson();
        },
      );
    }
    if (path.startsWith('${ApiEndpoints.sales}/')) {
      final id = path.substring(ApiEndpoints.sales.length + 1);
      return _item(
        verb: verb,
        get: () => _byId(sales, id)?.toJson(),
        replace: () {
          final next = Sale.fromJson({..._asMap(body), 'id': id});
          sales = [
            for (final item in sales)
              if (item.id == id) next else item,
          ];
          return next.toJson();
        },
        remove: () => sales = [
          for (final item in sales)
            if (item.id != id) item,
        ],
      );
    }

    if (path == ApiEndpoints.finance) {
      return _collection(
        verb: verb,
        listJson: () => finance.map((e) => e.toJson()).toList(),
        add: () {
          final entry = FinancialEntry.fromJson(_asMap(body));
          finance = [entry, ...finance];
          return entry.toJson();
        },
      );
    }
    if (path.startsWith('${ApiEndpoints.finance}/')) {
      final id = path.substring(ApiEndpoints.finance.length + 1);
      return _item(
        verb: verb,
        get: () => _byId(finance, id)?.toJson(),
        replace: () {
          final next = FinancialEntry.fromJson({..._asMap(body), 'id': id});
          finance = [
            for (final item in finance)
              if (item.id == id) next else item,
          ];
          return next.toJson();
        },
        remove: () => finance = [
          for (final item in finance)
            if (item.id != id) item,
        ],
      );
    }

    return const ApiResponse(
      statusCode: 404,
      data: {'message': 'Rota simulada não encontrada.'},
    );
  }

  ApiResponse _login(Object? body) {
    final map = _asMap(body);
    // Password is read only to validate length, then dropped. Never stored.
    final email = map['email'] as String? ?? '';
    final password = map['password'] as String? ?? '';
    final companyId = map['companyId'] as String? ?? '';
    map.remove('password');

    if (email.trim().isEmpty || !email.contains('@')) {
      return const ApiResponse(
        statusCode: 401,
        data: {'message': 'Credenciais inválidas.'},
      );
    }
    if (password.length < 6 || companyId.trim().length < 3) {
      return const ApiResponse(
        statusCode: 401,
        data: {'message': 'Credenciais inválidas.'},
      );
    }

    final token = AccessToken(
      value:
          'mock.${_random.nextInt(1 << 30).toRadixString(16)}${_random.nextInt(1 << 30).toRadixString(16)}',
      expiresAt: clock().add(const Duration(hours: 8)),
    );
    _tokens.add(token.value);
    return ApiResponse(
      statusCode: 200,
      data: {
        'accessToken': token.value,
        'tokenType': 'Bearer',
        'expiresIn': 28800,
        'user': {
          'email': email.trim(),
          'companyId': companyId.trim(),
          'companyName': 'Alfa Comercial Ltda',
        },
      },
    );
  }

  ApiResponse _collection({
    required String verb,
    required List<Map<String, dynamic>> Function() listJson,
    required Map<String, dynamic> Function() add,
  }) {
    return switch (verb) {
      'GET' => ApiResponse(statusCode: 200, data: listJson()),
      'POST' => ApiResponse(statusCode: 201, data: add()),
      _ => const ApiResponse(statusCode: 405, data: {'message': 'Método não permitido.'}),
    };
  }

  ApiResponse _item({
    required String verb,
    required Map<String, dynamic>? Function() get,
    required Map<String, dynamic> Function() replace,
    required void Function() remove,
  }) {
    if (verb == 'GET') {
      final found = get();
      if (found == null) {
        return const ApiResponse(
          statusCode: 404,
          data: {'message': 'Registro não encontrado.'},
        );
      }
      return ApiResponse(statusCode: 200, data: found);
    }
    if (verb == 'PUT') {
      if (get() == null) {
        return const ApiResponse(
          statusCode: 404,
          data: {'message': 'Registro não encontrado.'},
        );
      }
      return ApiResponse(statusCode: 200, data: replace());
    }
    if (verb == 'DELETE') {
      if (get() == null) {
        return const ApiResponse(
          statusCode: 404,
          data: {'message': 'Registro não encontrado.'},
        );
      }
      remove();
      return const ApiResponse(statusCode: 204);
    }
    return const ApiResponse(
      statusCode: 405,
      data: {'message': 'Método não permitido.'},
    );
  }

  T? _byId<T>(List<T> items, String id) {
    for (final item in items) {
      final currentId = switch (item) {
        Customer(:final id) => id,
        Product(:final id) => id,
        Sale(:final id) => id,
        FinancialEntry(:final id) => id,
        _ => '',
      };
      if (currentId == id) return item;
    }
    return null;
  }

  String? _bearer(Map<String, String>? headers) {
    final raw = headers?['Authorization'] ?? headers?['authorization'];
    if (raw == null || !raw.startsWith('Bearer ')) return null;
    return raw.substring(7);
  }

  Map<String, dynamic> _asMap(Object? body) {
    if (body is Map<String, dynamic>) return Map<String, dynamic>.from(body);
    if (body is Map) return Map<String, dynamic>.from(body);
    if (body is String) {
      return Map<String, dynamic>.from(jsonDecode(body) as Map);
    }
    return {};
  }
}
