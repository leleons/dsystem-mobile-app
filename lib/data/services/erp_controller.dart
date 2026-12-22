import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/formatters.dart';
import '../mock/mock_customers.dart';
import '../mock/mock_finance.dart';
import '../mock/mock_products.dart';
import '../mock/mock_sales.dart';
import '../models/customer.dart';
import '../models/dashboard_snapshot.dart';
import '../models/financial_entry.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../persistence/local_persistence.dart';
import 'customer_service.dart';
import 'finance_service.dart';
import 'product_service.dart';
import 'sale_service.dart';

class ErpController extends ChangeNotifier {
  ErpController({
    LocalPersistence? persistence,
    DateTime Function()? clock,
  }) : persistence = persistence ?? MemoryPersistence(),
       clock = clock ?? DateTime.now {
    customers = CustomerService(this);
    products = ProductService(this);
    sales = SaleService(this);
    finance = FinanceService(this);
  }

  static const storageKey = 'dsystem.erp.v1';

  final LocalPersistence persistence;
  final DateTime Function() clock;

  late final CustomerService customers;
  late final ProductService products;
  late final SaleService sales;
  late final FinanceService finance;

  List<Customer> _customers = [];
  List<Product> _products = [];
  List<Sale> _sales = [];
  List<FinancialEntry> _finance = [];
  bool _loaded = false;

  List<Customer> get customerList => List.unmodifiable(_customers);
  List<Product> get productList => List.unmodifiable(_products);
  List<Sale> get saleList => List.unmodifiable(_sales);
  List<FinancialEntry> get financeList => List.unmodifiable(_finance);
  bool get isLoaded => _loaded;
  DateTime get now => clock();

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
        _fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seed();
      }
    }
    finance.refreshOverdueStatuses();
    _recalculateBalances();
    _loaded = true;
    notifyListeners();
    await _save();
  }

  Future<void> resetToSeed() async {
    _seed();
    finance.refreshOverdueStatuses();
    _recalculateBalances();
    notifyListeners();
    await _save();
  }

  void _seed() {
    _customers = List.of(MockCustomers.all);
    _products = List.of(MockProducts.all);
    _sales = List.of(MockSales.all);
    _finance = List.of(MockFinance.all);
  }

  void commit() {
    finance.refreshOverdueStatuses();
    _recalculateBalances();
    notifyListeners();
    unawaited(_save());
  }

  Future<void> _save() async {
    await persistence.write(storageKey, jsonEncode(_toJson()));
  }

  Map<String, dynamic> _toJson() => {
    'customers': _customers.map((e) => e.toJson()).toList(),
    'products': _products.map((e) => e.toJson()).toList(),
    'sales': _sales.map((e) => e.toJson()).toList(),
    'finance': _finance.map((e) => e.toJson()).toList(),
  };

  void _fromJson(Map<String, dynamic> json) {
    _customers = [
      for (final item in json['customers'] as List)
        Customer.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
    _products = [
      for (final item in json['products'] as List)
        Product.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
    _sales = [
      for (final item in json['sales'] as List)
        Sale.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
    _finance = [
      for (final item in json['finance'] as List)
        FinancialEntry.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  void replaceCustomers(List<Customer> value) => _customers = value;
  void replaceProducts(List<Product> value) => _products = value;
  void replaceSales(List<Sale> value) => _sales = value;
  void replaceFinance(List<FinancialEntry> value) => _finance = value;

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
