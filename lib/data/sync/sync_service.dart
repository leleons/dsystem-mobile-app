import '../models/erp_snapshot.dart';
import '../repositories/snapshot_repository.dart';

class SyncResult {
  const SyncResult({required this.pulled, required this.pushed});

  final bool pulled;
  final bool pushed;
}

/// Ponto único de pull/push. No mock só ecoa o snapshot.
class SyncService {
  SyncService(this._repository);

  final SnapshotRepository _repository;

  Future<ErpSnapshot> pull() => _repository.get();

  Future<ErpSnapshot> push(ErpSnapshot snapshot) => _repository.put(snapshot);

  Future<SyncResult> reconcile(ErpSnapshot local) async {
    await push(local);
    await pull();
    return const SyncResult(pulled: true, pushed: true);
  }
}
