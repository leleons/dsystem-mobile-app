import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../core/status_labels.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/financial_entry.dart';

class FinanceDetailScreen extends StatelessWidget {
  const FinanceDetailScreen({super.key, required this.entry});

  final FinancialEntry entry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Título financeiro')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          DsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.description,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    StatusChip(
                      label: StatusLabels.finance(entry.status),
                      tone: StatusLabels.financeTone(entry.status),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InfoRow(
                  label: 'Tipo',
                  value: StatusLabels.financeType(entry.type),
                ),
                InfoRow(label: 'Parceiro', value: entry.counterpart),
                InfoRow(label: 'Categoria', value: entry.category),
                InfoRow(label: 'Documento', value: entry.document),
                InfoRow(
                  label: 'Valor',
                  value: Formatters.currency(entry.amount),
                ),
                InfoRow(
                  label: 'Vencimento',
                  value: Formatters.date(entry.dueDate),
                ),
                InfoRow(
                  label: 'Pagamento',
                  value: entry.paidAt == null
                      ? '—'
                      : Formatters.date(entry.paidAt!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
