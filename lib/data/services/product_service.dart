import '../../core/errors.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../validators/product_validators.dart';
import 'erp_controller.dart';

class ProductService {
  ProductService(this._erp);

  final ErpController _erp;

  List<Product> search(String query, {String? category, bool? lowStockOnly}) {
    final text = query.trim().toLowerCase();
    return _erp.productList.where((product) {
      if (category != null && product.category != category) return false;
      if (lowStockOnly == true && !product.isLowStock) return false;
      if (text.isEmpty) return true;
      return product.name.toLowerCase().contains(text) ||
          product.sku.toLowerCase().contains(text) ||
          product.supplier.toLowerCase().contains(text);
    }).toList();
  }

  List<String> get categories {
    final values = {
      for (final product in _erp.productList) product.category,
    };
    return values.toList()..sort();
  }

  Future<Product> create({
    required String sku,
    required String name,
    required String category,
    required String unit,
    required double price,
    required double cost,
    required int stock,
    required int minStock,
    required String supplier,
    required String description,
  }) {
    return _erp.mutate(() async {
      _assertValid(
        sku: sku,
        name: name,
        category: category,
        unit: unit,
        price: price,
        cost: cost,
        stock: stock,
        minStock: minStock,
      );
      _assertUniqueSku(sku);
      final product = Product(
        id: _erp.nextId('p'),
        sku: sku.trim().toUpperCase(),
        name: name.trim(),
        category: category.trim(),
        unit: unit.trim().toUpperCase(),
        price: price,
        cost: cost,
        stock: stock,
        minStock: minStock,
        supplier: supplier.trim(),
        description: description.trim(),
      );
      final created = await _erp.productsRepo.create(product);
      _erp.replaceProducts([..._erp.productList, created]);
      await _erp.persistCache();
      return created;
    });
  }

  Future<Product> update(
    String id, {
    required String sku,
    required String name,
    required String category,
    required String unit,
    required double price,
    required double cost,
    required int stock,
    required int minStock,
    required String supplier,
    required String description,
  }) {
    return _erp.mutate(() async {
      final current = _erp.productById(id);
      if (current == null) throw ErpException('Produto não encontrado.');
      _assertValid(
        sku: sku,
        name: name,
        category: category,
        unit: unit,
        price: price,
        cost: cost,
        stock: stock,
        minStock: minStock,
      );
      _assertUniqueSku(sku, ignoreId: id);
      final updated = current.copyWith(
        sku: sku.trim().toUpperCase(),
        name: name.trim(),
        category: category.trim(),
        unit: unit.trim().toUpperCase(),
        price: price,
        cost: cost,
        stock: stock,
        minStock: minStock,
        supplier: supplier.trim(),
        description: description.trim(),
      );
      final saved = await _erp.productsRepo.update(updated);
      _erp.replaceProducts([
        for (final product in _erp.productList)
          if (product.id == id) saved else product,
      ]);
      await _erp.persistCache();
      return saved;
    });
  }

  Future<void> delete(String id) {
    return _erp.mutate(() async {
      final current = _erp.productById(id);
      if (current == null) throw ErpException('Produto não encontrado.');
      final used = _erp.saleList.any(
        (sale) =>
            sale.status != SaleStatus.cancelled &&
            sale.items.any((item) => item.productId == id),
      );
      if (used) {
        throw ErpException(
          'Não é possível excluir produto usado em pedidos ativos.',
        );
      }
      await _erp.productsRepo.delete(id);
      _erp.replaceProducts([
        for (final product in _erp.productList)
          if (product.id != id) product,
      ]);
      await _erp.persistCache();
    });
  }

  void _assertValid({
    required String sku,
    required String name,
    required String category,
    required String unit,
    required double price,
    required double cost,
    required int stock,
    required int minStock,
  }) {
    final errors = [
      ProductValidators.sku(sku),
      ProductValidators.name(name),
      ProductValidators.category(category),
      ProductValidators.unit(unit),
      if (price <= 0) 'Preço de venda deve ser maior que zero',
      if (cost < 0) 'Custo não pode ser negativo',
      if (stock < 0) 'Estoque não pode ser negativo',
      if (minStock < 0) 'Estoque mínimo não pode ser negativo',
    ].whereType<String>();
    if (errors.isNotEmpty) throw ErpException(errors.first);
  }

  void _assertUniqueSku(String sku, {String? ignoreId}) {
    final normalized = sku.trim().toUpperCase();
    final duplicate = _erp.productList.any((product) {
      if (product.id == ignoreId) return false;
      return product.sku.toUpperCase() == normalized;
    });
    if (duplicate) throw ErpException('Já existe um produto com este SKU.');
  }
}
