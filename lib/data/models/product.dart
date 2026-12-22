class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.unit,
    required this.price,
    required this.cost,
    required this.stock,
    required this.minStock,
    required this.supplier,
    required this.description,
  });

  final String id;
  final String sku;
  final String name;
  final String category;
  final String unit;
  final double price;
  final double cost;
  final int stock;
  final int minStock;
  final String supplier;
  final String description;

  bool get isLowStock => stock <= minStock;
  double get marginPercent => price <= 0 ? 0 : ((price - cost) / price) * 100;
}
