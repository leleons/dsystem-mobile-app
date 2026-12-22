import '../models/customer.dart';
import '../models/financial_entry.dart';
import '../models/product.dart';
import '../models/sale.dart';
import 'mock_customers.dart';
import 'mock_finance.dart';
import 'mock_products.dart';
import 'mock_sales.dart';

/// Seed data used on first launch (copied into [ErpController]).
class MockRepository {
  MockRepository._();
  static final MockRepository instance = MockRepository._();

  List<Customer> get customers => MockCustomers.all;
  List<Product> get products => MockProducts.all;
  List<Sale> get sales => MockSales.all;
  List<FinancialEntry> get finance => MockFinance.all;
}
