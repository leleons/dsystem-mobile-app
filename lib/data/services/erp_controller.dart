import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/api/http_client.dart';
import '../../core/errors.dart';
import '../../core/formatters.dart';
import '../mock/mock_customers.dart';
import '../mock/mock_finance.dart';
import '../mock/mock_products.dart';
import '../mock/mock_sales.dart';
import '../models/customer.dart';
import '../models/dashboard_snapshot.dart';
import '../models/erp_snapshot.dart';
import '../models/financial_entry.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../persistence/local_persistence.dart';
import '../repositories/customer_repository.dart';
import '../repositories/finance_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/sale_repository.dart';
import '../repositories/snapshot_repository.dart';
import '../sync/sync_service.dart';
import 'customer_service.dart';
import 'finance_service.dart';
import 'product_service.dart';
import 'sale_service.dart';

class ErpController extends ChangeNotifier {
  ErpController({
    required AppHttpClient http,
    LocalPersistence? persistence,
    DateTime Function()? clock,
    this.hydrateRemote,
    this.onUnauthorized,
  }) : http = http,
       persistence = persistence ?? MemoryPersistence(),
       clock = clock ?? DateTime.now {
    customersRepo = CustomerRepository(http);
    productsRepo = ProductRepository(http);
    salesRepo = SaleRepository(http);
    financeRepo = FinanceRepository(http);
    snapshotRepo = SnapshotRepository(http);
    sync = SyncService(snapshotRepo);
    customers = CustomerService(this);
    products = ProductService(this);
    sales = SaleService(this);
    finance = FinanceService(this);
  }

  static const storageKey = 'dsystem.erp.v1';

  final AppHttpClient http;
  final LocalPersistence persistence;
  final DateTime Function() clock;
  final void Function(ErpSnapshot snapshot)? hydrateRemote;
  final void Function()? onUnauthorized;

  late final CustomerRepository customersRepo;
  late final ProductRepository productsRepo;
  late final SaleRepository salesRepo;
  late final FinanceRepository financeRepo;
  late final SnapshotRepository snapshotRepo;
  late final SyncService sync;
  late final CustomerService customers;
  late final ProductService products;
  late final SaleService sales;
  late final FinanceService finance;

  List<Customer> _customers = [];
  List<Product> _products = [];
  List<Sale> _sales = [];
  List<FinancialEntry> _finance = [];
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  List<Customer> get customerList => List.unmodifiable(_customers);
  List<Product> get productList => List.unmodifiable(_products);
  List<Sale> get saleList => List.unmodifiable(_sales);
  List<FinancialEntry> get financeList => List.unmodifiable(_finance);
  bool get isLoaded => _loaded;
  bool get busy => _busy;
  String? get error => _error;
  DateTime get now => clock();

  ErpSnapshot get currentSnapshot => ErpSnapshot(
    customers: customerList,
    products: productList,
    sales: saleList,
    finance: financeList,
  );

  Customer? customerById(String id) {
    for (final customer in _customers) {
      if (customer.id == id) return customer;
    }
    return null;
  }

  Product? productById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Sale? saleById(String id) {
    for (final sale in _sales) {
      if (sale.id == id) return sale;
    }
    return null;
  }

  FinancialEntry? financeById(String id) {
    for (final entry in _finance) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  List<Sale> salesForCustomer(String customerId) =>
      _sales.where((sale) => sale.customerId == customerId).toList();

  String nextId(String prefix) => '$prefix${now.microsecondsSinceEpoch}';

  Future<void> load() async {
    await persistence.init();
    final raw = await persistence.read(storageKey);
    if (raw == null || raw.isEmpty) {
      _seed();
    } else {
      try {
        applySnapshot(ErpSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {
        _seed();
      }
    }
    finance.refreshOverdueStatuses();
    _recalculateBalances();
    hydrateRemote?.call(currentSnapshot);
    _loaded = true;
    notifyListeners();
    await _saveLocal();
  }

  Future<void> resetToSeed() async {
    _seed();
    finance.refreshOverdueStatuses();
    _recalculateBalances();
    hydrateRemote?.call(currentSnapshot);
    notifyListeners();
    await _saveLocal();
  }

  void applySnapshot(ErpSnapshot snapshot) {
    _customers = List.of(snapshot.customers);
    _products = List.of(snapshot.products);
    _sales = List.of(snapshot.sales);
    _finance = List.of(snapshot.finance);
  }

  void _seed() {
    applySnapshot(
      ErpSnapshot(
        customers: List.of(MockCustomers.all),
        products: List.of(MockProducts.all),
        sales: List.of(MockSales.all),
        finance: List.of(MockFinance.all),
      ),
    );
  }

  /// GET snapshot from the HTTP layer and refresh the local cache.
  Future<void> syncWithRemote() async {
    await mutate(() async {
      final remote = await sync.pull();
      applySnapshot(remote);
      finance.refreshOverdueStatuses();
      _recalculateBalances();
      await _saveLocal();
    });
  }

  Future<T> mutate<T>(Future<T> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      return await action();
    } on UnauthorizedException {
      _error = 'Sessão expirada. Entre novamente.';
      onUnauthorized?.call();
      rethrow;
    } on ErpException catch (error) {
      _error = error.message;
      rethrow;
    } catch (error) {
      _error = 'Não foi possível concluir a operação.';
      throw ErpException(_error!);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> saveLocal() => _saveLocal();

  Future<void> persistCache() async {
    finishLocalMutation();
    await _saveLocal();
    await sync.push(currentSnapshot);
  }

  void replaceCustomers(List<Customer> value) => _customers = value;
  void replaceProducts(List<Product> value) => _products = value;
  void replaceSales(List<Sale> value) => _sales = value;
  void replaceFinance(List<FinancialEntry> value) => _finance = value;

  void finishLocalMutation() {
    finance.refreshOverdueStatuses();
    _recalculateBalances();
  }

  Future<void> _saveLocal() async {
    await persistence.write(storageKey, jsonEncode(currentSnapshot.toJson()));
  }

  void _recalculateBalances() {
    _customers = [
      for (final customer in _customers)
        customer.copyWith(
          openBalance: _finance
              .where(
                (entry) =>
                    entry.type == FinanceType.receivable &&
                    entry.isPending &&
                    entry.customerId == customer.id,
              )
              .fold<double>(0, (sum, entry) => sum + entry.amount),
        ),
    ];
  }

  DashboardSnapshot get dashboard {
    final current = now;
    final currentMonth = DateTime(current.year, current.month);
    final previousMonth = DateTime(current.year, current.month - 1);

    double revenueIn(DateTime month) {
      return _sales
          .where(
            (sale) =>
                sale.status != SaleStatus.cancelled &&
                sale.date.year == month.year &&
                sale.date.month == month.month,
          )
          .fold<double>(0, (sum, sale) => sum + sale.total);
    }

    final salesThisMonth = _sales.where(
      (sale) =>
          sale.status != SaleStatus.cancelled &&
          sale.date.year == currentMonth.year &&
          sale.date.month == currentMonth.month,
    );

    final points = <MonthlyPoint>[];
    for (var i = 5; i >= 0; i--) {
      final month = DateTime(current.year, current.month - i);
      points.add(
        MonthlyPoint(
          label: Formatters.monthLabel(month),
          amount: revenueIn(month),
        ),
      );
    }

    final pendingReceivables = _finance.where(
      (entry) => entry.type == FinanceType.receivable && entry.isPending,
    );
    final pendingPayables = _finance.where(
      (entry) => entry.type == FinanceType.payable && entry.isPending,
    );
    final overdue = _finance.where(
      (entry) => entry.status == FinanceStatus.overdue,
    );

    return DashboardSnapshot(
      monthlyRevenue: revenueIn(currentMonth),
      previousMonthRevenue: revenueIn(previousMonth),
      salesCount: salesThisMonth.length,
      customerCount: _customers
          .where((customer) => customer.status == CustomerStatus.active)
          .length,
      lowStock: _products.where((product) => product.isLowStock).toList(),
      revenueByMonth: points,
      receivables: pendingReceivables.fold<double>(0, (sum, e) => sum + e.amount),
      payables: pendingPayables.fold<double>(0, (sum, e) => sum + e.amount),
      overdueAmount: overdue.fold<double>(0, (sum, e) => sum + e.amount),
      pendingAmount: _finance
          .where((entry) => entry.isPending)
          .fold<double>(0, (sum, e) => sum + e.amount),
      totalStock: _products.fold<int>(0, (sum, product) => sum + product.stock),
      inventoryValue: _products.fold<double>(
        0,
        (sum, product) => sum + product.inventoryValue,
      ),
    );
  }
}
