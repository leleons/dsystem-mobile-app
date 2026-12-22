import '../../core/parsers.dart';

abstract final class SaleValidators {
  static String? customer(String? customerId) {
    if (customerId == null || customerId.isEmpty) {
      return 'Selecione o cliente';
    }
    return null;
  }

  static String? paymentMethod(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe a forma de pagamento';
    return null;
  }

  static String? quantity(String? value) {
    final qty = Parsers.integer(value ?? '');
    if (qty == null) return 'Informe a quantidade';
    if (qty < 1) return 'Quantidade deve ser pelo menos 1';
    return null;
  }

  static String? items(int count) {
    if (count < 1) return 'Adicione pelo menos um produto';
    return null;
  }
}
