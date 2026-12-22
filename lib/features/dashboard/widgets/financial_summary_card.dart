import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ds_card.dart';
import '../../../data/models/dashboard_snapshot.dart';

class FinancialSummaryCard extends StatelessWidget {
  const FinancialSummaryCard({super.key, required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumo financeiro',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          _row('Contas a receber', snapshot.receivables, AppColors.success),
          const SizedBox(height: 10),
          _row('Contas a pagar', snapshot.payables, AppColors.warning),
          const SizedBox(height: 10),
          _row(
            'Títulos em atraso',
            snapshot.overdueAmount,
            AppColors.danger,
          ),
          const SizedBox(height: 10),
          _row('Pendentes', snapshot.pendingAmount, AppColors.info),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          _row(
            'Saldo operacional',
            snapshot.balance,
            snapshot.balance >= 0 ? AppColors.accentSoft : AppColors.danger,
            emphasize: true,
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double amount, Color color, {bool emphasize = false}) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: emphasize ? AppColors.white : AppColors.muted,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          Formatters.currency(amount),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: emphasize ? 16 : 14,
          ),
        ),
      ],
    );
  }
}
