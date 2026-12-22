import 'package:dsystem_mobile/app_container.dart';
import 'package:dsystem_mobile/core/errors.dart';
import 'package:dsystem_mobile/data/models/customer.dart';
import 'package:dsystem_mobile/data/models/financial_entry.dart';
import 'package:dsystem_mobile/data/models/sale.dart';
import 'package:dsystem_mobile/data/persistence/local_persistence.dart';
import 'package:dsystem_mobile/data/services/erp_controller.dart';
import 'package:dsystem_mobile/data/services/sale_service.dart';
import 'package:dsystem_mobile/data/validators/customer_validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<AppContainer> loadedApp([LocalPersistence? persistence]) async {
  final app = AppContainer.testing(
    persistence: persistence,
    clock: () => DateTime(2026, 12, 22, 10, 0, 0),
  );
  await app.erp.load();
  await app.session.login(
    email: 'gerente@alfacomercial.com.br',
    password: 'demo123',
    companyId: 'ALFA',
  );
  return app;
}

Future<ErpController> loadedErp() async => (await loadedApp()).erp;

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  test('customer validators accept CPF and CNPJ', () {
    expect(CustomerValidators.document('39053344705'), isNull);
    expect(CustomerValidators.document('12.345.678/0001-90'), isNull);
    expect(CustomerValidators.document('123'), isNotNull);
  });

  test('customer CRUD, search by CNPJ digits and unique document', () async {
    final erp = await loadedErp();
    final created = await erp.customers.create(
      name: 'Beta Comercio Ltda',
      tradeName: 'Beta',
      document: '11222333000181',
      email: 'beta@empresa.com',
      phone: '1133334444',
      city: 'Santos',
      state: 'sp',
      segment: 'Varejo',
      status: CustomerStatus.active,
      creditLimit: 8000,
    );

    expect(created.state, 'SP');
    expect(erp.customers.search('11222333').map((c) => c.id), contains(created.id));
    expect(erp.customers.search('Beta').first.tradeName, 'Beta');

    await expectLater(
      erp.customers.create(
        name: 'Outra',
        tradeName: 'Outra',
        document: '11.222.333/0001-81',
        email: 'outra@empresa.com',
        phone: '11988887777',
        city: 'Santos',
        state: 'SP',
        segment: 'Varejo',
        status: CustomerStatus.active,
        creditLimit: 1,
      ),
      throwsA(isA<ErpException>()),
    );

    await erp.customers.update(
      created.id,
      name: 'Beta Comercio Ltda',
      tradeName: 'Beta Plus',
      document: '11222333000181',
      email: 'beta@empresa.com',
      phone: '1133334444',
      city: 'Santos',
      state: 'SP',
      segment: 'Varejo',
      status: CustomerStatus.inactive,
      creditLimit: 9000,
    );
    expect(erp.customerById(created.id)!.tradeName, 'Beta Plus');

    await erp.customers.delete(created.id);
    expect(erp.customerById(created.id), isNull);
  });

  test('cannot delete customer with active orders', () async {
    final erp = await loadedErp();
    await expectLater(
      erp.customers.delete('c1'),
      throwsA(isA<ErpException>()),
    );
  });

  test('product CRUD, sale price, stock and low-stock flag', () async {
    final erp = await loadedErp();
    final product = await erp.products.create(
      sku: 'tst-9',
      name: 'Fita isolante',
      category: 'Elétrica',
      unit: 'un',
      price: 12.5,
      cost: 4,
      stock: 2,
      minStock: 5,
      supplier: '3M',
      description: 'Fita 20m',
    );

    expect(product.sku, 'TST-9');
    expect(product.isLowStock, isTrue);
    expect(erp.products.search('', lowStockOnly: true).map((p) => p.id), contains(product.id));

    await erp.products.update(
      product.id,
      sku: 'TST-9',
      name: 'Fita isolante',
      category: 'Elétrica',
      unit: 'UN',
      price: 15,
      cost: 4,
      stock: 20,
      minStock: 5,
      supplier: '3M',
      description: 'Fita 20m',
    );
    expect(erp.productById(product.id)!.isLowStock, isFalse);
    expect(erp.productById(product.id)!.price, 15);

    await erp.products.delete(product.id);
    expect(erp.productById(product.id), isNull);
  });

  test('sale create decrements stock, totals and status generates receivable', () async {
    final erp = await loadedErp();
    final before = erp.productById('p4')!.stock;
    final sale = await erp.sales.create(
      customerId: 'c3',
      paymentMethod: 'PIX',
      items: const [
        SaleDraftItem(productId: 'p4', quantity: 2),
        SaleDraftItem(productId: 'p8', quantity: 1),
      ],
    );

    expect(sale.items.length, 2);
    expect(sale.subtotal, sale.total);
    expect(sale.total, closeTo(2 * 32.5 + 42.9, 0.001));
    expect(sale.status, SaleStatus.pending);
    expect(erp.productById('p4')!.stock, before - 2);
    expect(erp.financeList.any((e) => e.saleId == sale.id), isFalse);

    await erp.sales.updateStatus(sale.id, SaleStatus.billed);
    final receivable = erp.financeList.firstWhere((e) => e.saleId == sale.id);
    expect(receivable.type, FinanceType.receivable);
    expect(receivable.amount, sale.total);
    expect(erp.customerById('c3')!.openBalance, greaterThan(0));

    await erp.sales.updateStatus(sale.id, SaleStatus.cancelled);
    expect(erp.productById('p4')!.stock, before);
    expect(erp.financeList.any((e) => e.saleId == sale.id), isFalse);
  });

  test('insufficient stock is rejected', () async {
    final erp = await loadedErp();
    await expectLater(
      erp.sales.create(
        customerId: 'c3',
        paymentMethod: 'PIX',
        items: const [SaleDraftItem(productId: 'p10', quantity: 999)],
      ),
      throwsA(isA<ErpException>()),
    );
  });

  test('finance records payment and dashboard stays in sync', () async {
    final erp = await loadedErp();
    final beforeReceivables = erp.dashboard.receivables;
    final overdue = erp.financeList.firstWhere(
      (entry) => entry.id == 'f5',
    );
    expect(overdue.status, FinanceStatus.overdue);

    await erp.finance.recordPayment(overdue.id);
    expect(erp.financeById('f5')!.status, FinanceStatus.paid);
    expect(erp.dashboard.receivables, lessThan(beforeReceivables));
    expect(erp.dashboard.totalStock, greaterThan(0));
    expect(erp.dashboard.inventoryValue, greaterThan(0));
    expect(erp.dashboard.salesCount, greaterThan(0));
  });

  test('persistence reloads created records', () async {
    final memory = MemoryPersistence();
    final first = await loadedApp(memory);
    await first.erp.customers.create(
      name: 'Gama Ltda',
      tradeName: 'Gama',
      document: '99988877766',
      email: 'gama@ex.com',
      phone: '11911112222',
      city: 'Recife',
      state: 'PE',
      segment: 'Serviços',
      status: CustomerStatus.active,
      creditLimit: 1000,
    );

    final second = await loadedApp(memory);
    expect(second.erp.customers.search('Gama'), isNotEmpty);
    final cache = await memory.read('dsystem.erp.v1');
    final hint = await memory.read('dsystem.session.hint.v1');
    expect(cache, isNot(contains('demo123')));
    expect(cache, isNot(contains('"password"')));
    expect(cache, isNot(contains('accessToken')));
    expect(hint, isNot(contains('demo123')));
    expect(hint, isNot(contains('password')));
    expect(hint, isNot(contains('accessToken')));
    expect(hint, isNot(contains('mock.')));
  });
}
