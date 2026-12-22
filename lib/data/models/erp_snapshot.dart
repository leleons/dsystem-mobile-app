import 'customer.dart';
import 'financial_entry.dart';
import 'product.dart';
import 'sale.dart';

class ErpSnapshot {
  const ErpSnapshot({
    required this.customers,
    required this.products,
    required this.sales,
    required this.finance,
  });

  final List<Customer> customers;
  final List<Product> products;
  final List<Sale> sales;
  final List<FinancialEntry> finance;

  Map<String, dynamic> toJson() => {
    'customers': customers.map((e) => e.toJson()).toList(),
    'products': products.map((e) => e.toJson()).toList(),
    'sales': sales.map((e) => e.toJson()).toList(),
    'finance': finance.map((e) => e.toJson()).toList(),
  };

  factory ErpSnapshot.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> maps(String key) {
      final raw = json[key] as List? ?? const [];
      return [
        for (final item in raw) Map<String, dynamic>.from(item as Map),
      ];
    }

    return ErpSnapshot(
      customers: [for (final item in maps('customers')) Customer.fromJson(item)],
      products: [for (final item in maps('products')) Product.fromJson(item)],
      sales: [for (final item in maps('sales')) Sale.fromJson(item)],
      finance: [
        for (final item in maps('finance')) FinancialEntry.fromJson(item),
      ],
    );
  }
}
