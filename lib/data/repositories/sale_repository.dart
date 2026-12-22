import '../../core/api/api_config.dart';
import '../../core/api/http_client.dart';
import '../models/sale.dart';

class SaleRepository {
  SaleRepository(this._http);

  final AppHttpClient _http;

  Future<List<Sale>> list() async {
    final response = await _http.get(ApiEndpoints.sales);
    throwIfNotOk(response);
    final raw = response.data as List;
    return [
      for (final item in raw)
        Sale.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<Sale> create(Sale sale) async {
    final response = await _http.post(ApiEndpoints.sales, body: sale.toJson());
    throwIfNotOk(response);
    return Sale.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Sale> update(Sale sale) async {
    final response = await _http.put(
      ApiEndpoints.sale(sale.id),
      body: sale.toJson(),
    );
    throwIfNotOk(response);
    return Sale.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<void> delete(String id) async {
    final response = await _http.delete(ApiEndpoints.sale(id));
    throwIfNotOk(response);
  }
}
