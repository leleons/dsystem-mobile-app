import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/status_labels.dart';
import '../../core/ui_feedback.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/financial_entry.dart';
import '../../data/services/erp_controller.dart';

class FinanceDetailScreen extends StatelessWidget {
  const FinanceDetailScreen({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context) {
    final entry = context.watch<ErpController>().financeById(entryId);
    if (entry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Título financeiro')),
        body: const Center(child: Text('Título não encontrado.')),
      );
    }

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
          if (entry.status != FinanceStatus.paid) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _pay(context),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Registrar pagamento'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pay(BuildContext context) async {
    final confirmed = await confirmAction(
      context,
      title: 'Registrar pagamento',
      message: 'Confirma a baixa deste título no ambiente demonstrativo?',
      confirmLabel: 'Baixar',
    );
    if (!confirmed || !context.mounted) return;
    try {
      await context.read<ErpController>().finance.recordPayment(entryId);
      if (context.mounted) {
        showErpMessage(context, 'Pagamento registrado.');
      }
    } catch (error) {
      if (context.mounted) showErpError(context, error);
    }
  }
}
