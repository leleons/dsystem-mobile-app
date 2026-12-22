import '../../core/api/api_config.dart';
import '../../core/api/http_client.dart';
import '../models/customer.dart';

class CustomerRepository {
  CustomerRepository(this._http);

  final AppHttpClient _http;

  Future<List<Customer>> list() async {
    final response = await _http.get(ApiEndpoints.customers);
    throwIfNotOk(response);
    final raw = response.data as List;
    return [
      for (final item in raw)
        Customer.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<Customer> getById(String id) async {
    final response = await _http.get(ApiEndpoints.customer(id));
    throwIfNotOk(response);
    return Customer.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Customer> create(Customer customer) async {
    final response = await _http.post(
      ApiEndpoints.customers,
      body: customer.toJson(),
    );
    throwIfNotOk(response);
    return Customer.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Customer> update(Customer customer) async {
    final response = await _http.put(
      ApiEndpoints.customer(customer.id),
      body: customer.toJson(),
    );
    throwIfNotOk(response);
    return Customer.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<void> delete(String id) async {
    final response = await _http.delete(ApiEndpoints.customer(id));
    throwIfNotOk(response);
  }
}
