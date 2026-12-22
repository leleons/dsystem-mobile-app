import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/status_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/empty_result.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/search_field.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/financial_entry.dart';
import '../../data/services/erp_controller.dart';
import 'finance_detail_screen.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final _search = TextEditingController();
  int _filter = 0;

  static const _filters = [
    'Todos',
    'A receber',
    'A pagar',
    'Em atraso',
    'Pagos',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final erp = context.watch<ErpController>();
    final snapshot = erp.dashboard;
    final type = switch (_filter) {
      1 => FinanceType.receivable,
      2 => FinanceType.payable,
      _ => null,
    };
    final status = switch (_filter) {
      3 => FinanceStatus.overdue,
      4 => FinanceStatus.paid,
      _ => null,
    };
    final entries = erp.finance.search(
      _search.text,
      type: type,
      status: status,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MiniKpi(
                      label: 'A receber',
                      value: Formatters.currency(snapshot.receivables),
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniKpi(
                      label: 'A pagar',
                      value: Formatters.currency(snapshot.payables),
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MiniKpi(
                      label: 'Em atraso',
                      value: Formatters.currency(snapshot.overdueAmount),
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniKpi(
                      label: 'Pendentes',
                      value: Formatters.currency(snapshot.pendingAmount),
                      color: AppColors.info,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SearchField(
                controller: _search,
                hintText: 'Buscar título, parceiro ou documento',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              FilterChipBar(
                labels: _filters,
                selectedIndex: _filter,
                onSelected: (index) => setState(() => _filter = index),
              ),
            ],
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? const EmptyResult(message: 'Nenhum título encontrado.')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final amountColor = entry.type == FinanceType.receivable
                        ? AppColors.success
                        : AppColors.warning;
                    return Material(
                      color: AppColors.navyCard,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: AppColors.navyBorder),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        title: Text(
                          entry.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${entry.counterpart}\nVenc. ${Formatters.date(entry.dueDate)}',
                        ),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Formatters.currency(entry.amount),
                              style: TextStyle(
                                color: amountColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            StatusChip(
                              label: StatusLabels.finance(entry.status),
                              tone: StatusLabels.financeTone(entry.status),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  FinanceDetailScreen(entryId: entry.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _MiniKpi extends StatelessWidget {
  const _MiniKpi({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DsCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
