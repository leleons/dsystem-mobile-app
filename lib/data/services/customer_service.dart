import '../../core/errors.dart';
import '../../core/parsers.dart';
import '../models/customer.dart';
import '../models/sale.dart';
import '../validators/customer_validators.dart';
import 'erp_controller.dart';

class CustomerService {
  CustomerService(this._erp);

  final ErpController _erp;

  List<Customer> search(String query, {CustomerStatus? status}) {
    final text = query.trim().toLowerCase();
    final digits = Parsers.digitsOnly(query);
    return _erp.customerList.where((customer) {
      if (status != null && customer.status != status) return false;
      if (text.isEmpty) return true;
      final documentDigits = Parsers.digitsOnly(customer.document);
      return customer.name.toLowerCase().contains(text) ||
          customer.tradeName.toLowerCase().contains(text) ||
          customer.document.toLowerCase().contains(text) ||
          customer.city.toLowerCase().contains(text) ||
          (digits.isNotEmpty && documentDigits.contains(digits));
    }).toList();
  }

  Future<Customer> create({
    required String name,
    required String tradeName,
    required String document,
    required String email,
    required String phone,
    required String city,
    required String state,
    required String segment,
    required CustomerStatus status,
    required double creditLimit,
  }) {
    return _erp.mutate(() async {
      _assertValid(
        name: name,
        tradeName: tradeName,
        document: document,
        email: email,
        phone: phone,
        city: city,
        state: state,
        creditLimit: creditLimit,
      );
      _assertUniqueDocument(document);
      final customer = Customer(
        id: _erp.nextId('c'),
        name: name.trim(),
        tradeName: tradeName.trim(),
        document: document.trim(),
        email: email.trim(),
        phone: phone.trim(),
        city: city.trim(),
        state: state.trim().toUpperCase(),
        segment: segment.trim().isEmpty ? 'Geral' : segment.trim(),
        status: status,
        creditLimit: creditLimit,
        openBalance: 0,
        since: _erp.now,
      );
      final created = await _erp.customersRepo.create(customer);
      _erp.replaceCustomers([..._erp.customerList, created]);
      await _erp.persistCache();
      return created;
    });
  }

  Future<Customer> update(
    String id, {
    required String name,
    required String tradeName,
    required String document,
    required String email,
    required String phone,
    required String city,
    required String state,
    required String segment,
    required CustomerStatus status,
    required double creditLimit,
  }) {
    return _erp.mutate(() async {
      final current = _erp.customerById(id);
      if (current == null) throw ErpException('Cliente não encontrado.');
      _assertValid(
        name: name,
        tradeName: tradeName,
        document: document,
        email: email,
        phone: phone,
        city: city,
        state: state,
        creditLimit: creditLimit,
      );
      _assertUniqueDocument(document, ignoreId: id);
      final updated = current.copyWith(
        name: name.trim(),
        tradeName: tradeName.trim(),
        document: document.trim(),
        email: email.trim(),
        phone: phone.trim(),
        city: city.trim(),
        state: state.trim().toUpperCase(),
        segment: segment.trim().isEmpty ? 'Geral' : segment.trim(),
        status: status,
        creditLimit: creditLimit,
      );
      final saved = await _erp.customersRepo.update(updated);
      _erp.replaceCustomers([
        for (final customer in _erp.customerList)
          if (customer.id == id) saved else customer,
      ]);
      await _erp.persistCache();
      return saved;
    });
  }

  Future<void> delete(String id) {
    return _erp.mutate(() async {
      final current = _erp.customerById(id);
      if (current == null) throw ErpException('Cliente não encontrado.');
      final hasSales = _erp.saleList.any(
        (sale) =>
            sale.customerId == id && sale.status != SaleStatus.cancelled,
      );
      if (hasSales) {
        throw ErpException(
          'Não é possível excluir cliente com pedidos ativos.',
        );
      }
      await _erp.customersRepo.delete(id);
      _erp.replaceCustomers([
        for (final customer in _erp.customerList)
          if (customer.id != id) customer,
      ]);
      await _erp.persistCache();
    });
  }

  void _assertValid({
    required String name,
    required String tradeName,
    required String document,
    required String email,
    required String phone,
    required String city,
    required String state,
    required double creditLimit,
  }) {
    final errors = [
      CustomerValidators.name(name),
      CustomerValidators.tradeName(tradeName),
      CustomerValidators.document(document),
      CustomerValidators.email(email),
      CustomerValidators.phone(phone),
      CustomerValidators.city(city),
      CustomerValidators.state(state),
      if (creditLimit < 0) 'Limite não pode ser negativo',
    ].whereType<String>();
    if (errors.isNotEmpty) throw ErpException(errors.first);
  }

  void _assertUniqueDocument(String document, {String? ignoreId}) {
    final digits = Parsers.digitsOnly(document);
    final duplicate = _erp.customerList.any((customer) {
      if (customer.id == ignoreId) return false;
      return Parsers.digitsOnly(customer.document) == digits;
    });
    if (duplicate) {
      throw ErpException('Já existe um cliente com este CPF/CNPJ.');
    }
  }
}
