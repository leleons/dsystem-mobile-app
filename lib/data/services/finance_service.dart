import '../../core/errors.dart';
import '../models/financial_entry.dart';
import 'erp_controller.dart';

class FinanceService {
  FinanceService(this._erp);

  final ErpController _erp;

  List<FinancialEntry> search(
    String query, {
    FinanceType? type,
    FinanceStatus? status,
  }) {
    final text = query.trim().toLowerCase();
    return _erp.financeList.where((entry) {
      if (type != null && entry.type != type) return false;
      if (status != null && entry.status != status) return false;
      if (text.isEmpty) return true;
      return entry.description.toLowerCase().contains(text) ||
          entry.counterpart.toLowerCase().contains(text) ||
          entry.document.toLowerCase().contains(text);
    }).toList();
  }

  Future<FinancialEntry> recordPayment(String id, {DateTime? paidAt}) {
    return _erp.mutate(() async {
      final current = _erp.financeById(id);
      if (current == null) throw ErpException('Título não encontrado.');
      if (current.status == FinanceStatus.paid) {
        throw ErpException('Este título já está pago.');
      }
      final updated = current.copyWith(
        status: FinanceStatus.paid,
        paidAt: paidAt ?? _erp.now,
      );
      final saved = await _erp.financeRepo.update(updated);
      _erp.replaceFinance([
        for (final entry in _erp.financeList)
          if (entry.id == id) saved else entry,
      ]);
      await _erp.persistCache();
      return saved;
    });
  }

  void refreshOverdueStatuses() {
    final today = DateTime(_erp.now.year, _erp.now.month, _erp.now.day);
    _erp.replaceFinance([
      for (final entry in _erp.financeList)
        if (entry.status == FinanceStatus.paid)
          entry
        else
          entry.copyWith(
            status: _isPast(entry.dueDate, today)
                ? FinanceStatus.overdue
                : FinanceStatus.open,
            clearPaidAt: true,
          ),
    ]);
  }

  bool _isPast(DateTime due, DateTime today) {
    final dueDay = DateTime(due.year, due.month, due.day);
    return dueDay.isBefore(today);
  }
}
