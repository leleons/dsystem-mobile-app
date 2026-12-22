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
  double get inventoryValue => price * stock;

  Product copyWith({
    String? sku,
    String? name,
    String? category,
    String? unit,
    double? price,
    double? cost,
    int? stock,
    int? minStock,
    String? supplier,
    String? description,
  }) {
    return Product(
      id: id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      supplier: supplier ?? this.supplier,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sku': sku,
    'name': name,
    'category': category,
    'unit': unit,
    'price': price,
    'cost': cost,
    'stock': stock,
    'minStock': minStock,
    'supplier': supplier,
    'description': description,
  };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      sku: json['sku'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      unit: json['unit'] as String,
      price: (json['price'] as num).toDouble(),
      cost: (json['cost'] as num).toDouble(),
      stock: json['stock'] as int,
      minStock: json['minStock'] as int,
      supplier: json['supplier'] as String,
      description: json['description'] as String,
    );
  }
}
