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

  double get total => items.fold(0, (sum, item) => sum + item.total);
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}
