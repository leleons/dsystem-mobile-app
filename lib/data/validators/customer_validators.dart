import '../../core/parsers.dart';
import '../models/customer.dart';

abstract final class CustomerValidators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe a razão social';
    if (text.length < 3) return 'Razão social muito curta';
    return null;
  }

  static String? tradeName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o nome fantasia';
    return null;
  }

  static String? document(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o CPF ou CNPJ';
    final digits = Parsers.digitsOnly(text);
    if (digits.length != 11 && digits.length != 14) {
      return 'CPF deve ter 11 dígitos ou CNPJ 14 dígitos';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o e-mail';
    if (!_email.hasMatch(text)) return 'E-mail inválido';
    return null;
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o telefone';
    if (Parsers.digitsOnly(text).length < 10) return 'Telefone inválido';
    return null;
  }

  static String? city(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe a cidade';
    return null;
  }

  static String? state(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o UF';
    if (text.length != 2) return 'UF deve ter 2 letras';
    return null;
  }

  static String? creditLimit(String? value) {
    final amount = Parsers.decimal(value ?? '');
    if (amount == null) return 'Informe o limite de crédito';
    if (amount < 0) return 'Limite não pode ser negativo';
    return null;
  }

  static CustomerStatus parseStatus(String? value) {
    return CustomerStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => CustomerStatus.active,
    );
  }
}
