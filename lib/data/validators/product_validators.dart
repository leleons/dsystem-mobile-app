import '../../core/parsers.dart';

abstract final class ProductValidators {
  static String? sku(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o SKU';
    return null;
  }

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o nome do produto';
    return null;
  }

  static String? category(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe a categoria';
    return null;
  }

  static String? unit(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe a unidade';
    return null;
  }

  static String? price(String? value) {
    final amount = Parsers.decimal(value ?? '');
    if (amount == null) return 'Informe o preço de venda';
    if (amount <= 0) return 'Preço de venda deve ser maior que zero';
    return null;
  }

  static String? cost(String? value) {
    final amount = Parsers.decimal(value ?? '');
    if (amount == null) return 'Informe o custo';
    if (amount < 0) return 'Custo não pode ser negativo';
    return null;
  }

  static String? stock(String? value) {
    final qty = Parsers.integer(value ?? '');
    if (qty == null) return 'Informe o estoque';
    if (qty < 0) return 'Estoque não pode ser negativo';
    return null;
  }

  static String? minStock(String? value) {
    final qty = Parsers.integer(value ?? '');
    if (qty == null) return 'Informe o mínimo';
    if (qty < 0) return 'Estoque mínimo não pode ser negativo';
    return null;
  }
}
