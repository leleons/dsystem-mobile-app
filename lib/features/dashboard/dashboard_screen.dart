import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/kpi_card.dart';
import '../../data/services/erp_controller.dart';
import 'widgets/financial_summary_card.dart';
import 'widgets/low_stock_card.dart';
import 'widgets/sales_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final snapshot = context.watch<ErpController>().dashboard;
    final kpis = [
      KpiCard(
        label: 'Faturamento do mês',
        value: Formatters.currency(snapshot.monthlyRevenue),
        icon: Icons.trending_up,
        trendLabel: Formatters.percent(snapshot.revenueDeltaPercent),
        trendPositive: snapshot.revenueDeltaPercent >= 0,
        accent: AppColors.accent,
      ),
      KpiCard(
        label: 'Vendas no mês',
        value: '${snapshot.salesCount}',
        icon: Icons.receipt_long_outlined,
        accent: AppColors.info,
      ),
      KpiCard(
        label: 'Clientes ativos',
        value: '${snapshot.customerCount}',
        icon: Icons.groups_outlined,
        accent: AppColors.success,
      ),
      KpiCard(
        label: 'Produtos em falta',
        value: '${snapshot.lowStock.length}',
        icon: Icons.warning_amber_rounded,
        accent: AppColors.warning,
      ),
    ];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList.list(
            children: [
              Text(
                _greeting(),
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                session.email,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _KpiGrid(cards: kpis),
              const SizedBox(height: 16),
              SalesChart(points: snapshot.revenueByMonth),
              const SizedBox(height: 16),
              FinancialSummaryCard(snapshot: snapshot),
              const SizedBox(height: 16),
              LowStockCard(
                products: snapshot.lowStock,
                totalStock: snapshot.totalStock,
                inventoryValue: snapshot.inventoryValue,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bom dia';
    if (hour < 18) return 'Boa tarde';
    return 'Boa noite';
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 960;
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: cards[i]),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 12),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 12),
            Expanded(child: cards[3]),
          ],
        ),
      ],
    );
  }
}
