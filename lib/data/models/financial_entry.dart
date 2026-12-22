enum FinanceType { receivable, payable }

enum FinanceStatus { paid, open, overdue }

class FinancialEntry {
  const FinancialEntry({
    required this.id,
    required this.description,
    required this.counterpart,
    required this.type,
    required this.status,
    required this.amount,
    required this.dueDate,
    required this.category,
    required this.document,
    this.paidAt,
  });

  final String id;
  final String description;
  final String counterpart;
  final FinanceType type;
  final FinanceStatus status;
  final double amount;
  final DateTime dueDate;
  final DateTime? paidAt;
  final String category;
  final String document;
}
