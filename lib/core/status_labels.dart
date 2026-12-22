import 'theme/app_colors.dart';
import 'widgets/status_chip.dart';
import '../data/models/customer.dart';
import '../data/models/financial_entry.dart';
import '../data/models/sale.dart';

abstract final class StatusLabels {
  static String customer(CustomerStatus status) => switch (status) {
    CustomerStatus.active => 'Ativo',
    CustomerStatus.inactive => 'Inativo',
    CustomerStatus.blocked => 'Bloqueado',
  };

  static StatusTone customerTone(CustomerStatus status) => switch (status) {
    CustomerStatus.active => StatusTone.success,
    CustomerStatus.inactive => StatusTone.neutral,
    CustomerStatus.blocked => StatusTone.danger,
  };

  static String sale(SaleStatus status) => switch (status) {
    SaleStatus.billed => 'Faturado',
    SaleStatus.pending => 'Pendente',
    SaleStatus.cancelled => 'Cancelado',
    SaleStatus.delivered => 'Entregue',
  };

  static StatusTone saleTone(SaleStatus status) => switch (status) {
    SaleStatus.billed => StatusTone.success,
    SaleStatus.pending => StatusTone.warning,
    SaleStatus.cancelled => StatusTone.danger,
    SaleStatus.delivered => StatusTone.info,
  };

  static String finance(FinanceStatus status) => switch (status) {
    FinanceStatus.paid => 'Pago',
    FinanceStatus.open => 'Em aberto',
    FinanceStatus.overdue => 'Atrasado',
  };

  static StatusTone financeTone(FinanceStatus status) => switch (status) {
    FinanceStatus.paid => StatusTone.success,
    FinanceStatus.open => StatusTone.warning,
    FinanceStatus.overdue => StatusTone.danger,
  };

  static String financeType(FinanceType type) => switch (type) {
    FinanceType.receivable => 'A receber',
    FinanceType.payable => 'A pagar',
  };
}

abstract final class Brand {
  static const name = 'DSystem';
  static const product = 'DSystem Mobile';
  static const tagline = 'ERP complementar';
  static const demoCompany = 'Alfa Comercial Ltda';
  static const accent = AppColors.accent;
}
