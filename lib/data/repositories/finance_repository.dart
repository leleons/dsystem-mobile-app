import '../../core/api/api_config.dart';
import '../../core/api/http_client.dart';
import '../models/financial_entry.dart';

class FinanceRepository {
  FinanceRepository(this._http);

  final AppHttpClient _http;

  Future<List<FinancialEntry>> list() async {
    final response = await _http.get(ApiEndpoints.finance);
    throwIfNotOk(response);
    final raw = response.data as List;
    return [
      for (final item in raw)
        FinancialEntry.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<FinancialEntry> create(FinancialEntry entry) async {
    final response = await _http.post(
      ApiEndpoints.finance,
      body: entry.toJson(),
    );
    throwIfNotOk(response);
    return FinancialEntry.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<FinancialEntry> update(FinancialEntry entry) async {
    final response = await _http.put(
      ApiEndpoints.financeEntry(entry.id),
      body: entry.toJson(),
    );
    throwIfNotOk(response);
    return FinancialEntry.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> delete(String id) async {
    final response = await _http.delete(ApiEndpoints.financeEntry(id));
    throwIfNotOk(response);
  }
}
