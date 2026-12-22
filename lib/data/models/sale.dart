enum SaleStatus { billed, pending, cancelled, delivered }

class SaleItem {
  const SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  double get total => quantity * unitPrice;

  SaleItem copyWith({
    String? productName,
    int? quantity,
    double? unitPrice,
  }) {
    return SaleItem(
      productId: productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
    );
  }
}

class Sale {
  const Sale({
    required this.id,
    required this.number,
    required this.customerId,
    required this.customerName,
    required this.date,
    required this.status,
    required this.paymentMethod,
    required this.items,
    this.notes,
  });

  final String id;
  final String number;
  final String customerId;
  final String customerName;
  final DateTime date;
  final SaleStatus status;
  final String paymentMethod;
  final List<SaleItem> items;
  final String? notes;

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get total => subtotal;
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Sale copyWith({
    String? customerId,
    String? customerName,
    DateTime? date,
    SaleStatus? status,
    String? paymentMethod,
    List<SaleItem>? items,
    String? notes,
  }) {
    return Sale(
      id: id,
      number: number,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      date: date ?? this.date,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      items: items ?? this.items,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'customerId': customerId,
    'customerName': customerName,
    'date': date.toIso8601String(),
    'status': status.name,
    'paymentMethod': paymentMethod,
    'items': items.map((item) => item.toJson()).toList(),
    'notes': notes,
  };

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['id'] as String,
      number: json['number'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String,
      date: DateTime.parse(json['date'] as String),
      status: SaleStatus.values.byName(json['status'] as String),
      paymentMethod: json['paymentMethod'] as String,
      items: [
        for (final item in json['items'] as List)
          SaleItem.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
      notes: json['notes'] as String?,
    );
  }
}
