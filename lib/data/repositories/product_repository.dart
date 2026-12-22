import '../../core/api/api_config.dart';
import '../../core/api/http_client.dart';
import '../models/product.dart';

class ProductRepository {
  ProductRepository(this._http);

  final AppHttpClient _http;

  Future<List<Product>> list() async {
    final response = await _http.get(ApiEndpoints.products);
    throwIfNotOk(response);
    final raw = response.data as List;
    return [
      for (final item in raw)
        Product.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<Product> create(Product product) async {
    final response = await _http.post(
      ApiEndpoints.products,
      body: product.toJson(),
    );
    throwIfNotOk(response);
    return Product.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Product> update(Product product) async {
    final response = await _http.put(
      ApiEndpoints.product(product.id),
      body: product.toJson(),
    );
    throwIfNotOk(response);
    return Product.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<void> delete(String id) async {
    final response = await _http.delete(ApiEndpoints.product(id));
    throwIfNotOk(response);
  }
}
