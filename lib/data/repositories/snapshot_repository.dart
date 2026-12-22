import '../../core/api/api_config.dart';
import '../../core/api/http_client.dart';
import '../models/erp_snapshot.dart';

/// GET/PUT of the full cache. Used by the future-sync hook.
class SnapshotRepository {
  SnapshotRepository(this._http);

  final AppHttpClient _http;

  Future<ErpSnapshot> get() async {
    final response = await _http.get(ApiEndpoints.snapshot);
    throwIfNotOk(response);
    return ErpSnapshot.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<ErpSnapshot> put(ErpSnapshot snapshot) async {
    final response = await _http.put(
      ApiEndpoints.snapshot,
      body: snapshot.toJson(),
    );
    throwIfNotOk(response);
    return ErpSnapshot.fromJson(Map<String, dynamic>.from(response.data as Map));
  }
}
