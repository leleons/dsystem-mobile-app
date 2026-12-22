import 'product.dart';

class MonthlyPoint {
  const MonthlyPoint({required this.label, required this.amount});

  final String label;
  final double amount;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.monthlyRevenue,
    required this.previousMonthRevenue,
    required this.salesCount,
    required this.customerCount,
    required this.lowStock,
    required this.revenueByMonth,
    required this.receivables,
    required this.payables,
    required this.overdueAmount,
    required this.pendingAmount,
    required this.totalStock,
    required this.inventoryValue,
  });

  final double monthlyRevenue;
  final double previousMonthRevenue;
  final int salesCount;
  final int customerCount;
  final List<Product> lowStock;
  final List<MonthlyPoint> revenueByMonth;
  final double receivables;
  final double payables;
  final double overdueAmount;
  final double pendingAmount;
  final int totalStock;
  final double inventoryValue;

  double get balance => receivables - payables;

  double get revenueDeltaPercent {
    if (previousMonthRevenue == 0) return 0;
    return ((monthlyRevenue - previousMonthRevenue) / previousMonthRevenue) *
        100;
  }
}
