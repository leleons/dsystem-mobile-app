import '../../core/formatters.dart';
import '../models/customer.dart';
import '../models/dashboard_snapshot.dart';
import '../models/financial_entry.dart';
import '../models/product.dart';
import '../models/sale.dart';
import 'mock_customers.dart';
import 'mock_finance.dart';
import 'mock_products.dart';
import 'mock_sales.dart';

class MockRepository {
  MockRepository._();
  static final MockRepository instance = MockRepository._();

  static final DateTime referenceDate = DateTime(2026, 12, 22);

  List<Customer> get customers => MockCustomers.all;
  List<Product> get products => MockProducts.all;
  List<Sale> get sales => MockSales.all;
  List<FinancialEntry> get finance => MockFinance.all;

  Customer? customerById(String id) {
    for (final customer in customers) {
      if (customer.id == id) return customer;
    }
    return null;
  }

  Product? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  List<Sale> salesForCustomer(String customerId) =>
      sales.where((s) => s.customerId == customerId).toList();

  DashboardSnapshot get dashboard {
    final currentMonth = DateTime(referenceDate.year, referenceDate.month);
    final previousMonth = DateTime(referenceDate.year, referenceDate.month - 1);

    double revenueIn(DateTime month) {
      return sales
          .where(
            (s) =>
                s.status != SaleStatus.cancelled &&
                s.date.year == month.year &&
                s.date.month == month.month,
          )
          .fold(0, (sum, s) => sum + s.total);
    }

    final salesThisMonth = sales
        .where(
          (s) =>
              s.status != SaleStatus.cancelled &&
              s.date.year == currentMonth.year &&
              s.date.month == currentMonth.month,
        )
        .toList();

    final points = <MonthlyPoint>[];
    for (var i = 5; i >= 0; i--) {
      final month = DateTime(referenceDate.year, referenceDate.month - i);
      points.add(
        MonthlyPoint(label: Formatters.monthLabel(month), amount: revenueIn(month)),
      );
    }

    final openReceivables = finance.where(
      (e) =>
          e.type == FinanceType.receivable && e.status != FinanceStatus.paid,
    );
    final openPayables = finance.where(
      (e) => e.type == FinanceType.payable && e.status != FinanceStatus.paid,
    );

    return DashboardSnapshot(
      monthlyRevenue: revenueIn(currentMonth),
      previousMonthRevenue: revenueIn(previousMonth),
      salesCount: salesThisMonth.length,
      customerCount: customers
          .where((c) => c.status == CustomerStatus.active)
          .length,
      lowStock: products.where((p) => p.isLowStock).toList(),
      revenueByMonth: points,
      receivables: openReceivables.fold(0, (sum, e) => sum + e.amount),
      payables: openPayables.fold(0, (sum, e) => sum + e.amount),
      overdueAmount: finance
          .where((e) => e.status == FinanceStatus.overdue)
          .fold(0, (sum, e) => sum + e.amount),
    );
  }
}
