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
    this.customerId,
    this.saleId,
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
  final String? customerId;
  final String? saleId;

  bool get isPending => status != FinanceStatus.paid;

  FinancialEntry copyWith({
    String? description,
    String? counterpart,
    FinanceType? type,
    FinanceStatus? status,
    double? amount,
    DateTime? dueDate,
    DateTime? paidAt,
    bool clearPaidAt = false,
    String? category,
    String? document,
    String? customerId,
    String? saleId,
  }) {
    return FinancialEntry(
      id: id,
      description: description ?? this.description,
      counterpart: counterpart ?? this.counterpart,
      type: type ?? this.type,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
      category: category ?? this.category,
      document: document ?? this.document,
      customerId: customerId ?? this.customerId,
      saleId: saleId ?? this.saleId,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'counterpart': counterpart,
    'type': type.name,
    'status': status.name,
    'amount': amount,
    'dueDate': dueDate.toIso8601String(),
    'paidAt': paidAt?.toIso8601String(),
    'category': category,
    'document': document,
    'customerId': customerId,
    'saleId': saleId,
  };

  factory FinancialEntry.fromJson(Map<String, dynamic> json) {
    return FinancialEntry(
      id: json['id'] as String,
      description: json['description'] as String,
      counterpart: json['counterpart'] as String,
      type: FinanceType.values.byName(json['type'] as String),
      status: FinanceStatus.values.byName(json['status'] as String),
      amount: (json['amount'] as num).toDouble(),
      dueDate: DateTime.parse(json['dueDate'] as String),
      paidAt: json['paidAt'] == null
          ? null
          : DateTime.parse(json['paidAt'] as String),
      category: json['category'] as String,
      document: json['document'] as String,
      customerId: json['customerId'] as String?,
      saleId: json['saleId'] as String?,
    );
  }
}
