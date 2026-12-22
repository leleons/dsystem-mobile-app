import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/status_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/ui_feedback.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/sale.dart';
import '../../data/services/erp_controller.dart';

class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key, required this.saleId});

  final String saleId;

  @override
  Widget build(BuildContext context) {
    final erp = context.watch<ErpController>();
    final sale = erp.saleById(saleId);
    if (sale == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pedido')),
        body: const Center(child: Text('Pedido não encontrado.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(sale.number)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          DsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Pedido de venda',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    StatusChip(
                      label: StatusLabels.sale(sale.status),
                      tone: StatusLabels.saleTone(sale.status),
                    ),
                  ],
                ),
                InfoRow(label: 'Cliente', value: sale.customerName),
                InfoRow(label: 'Emissão', value: Formatters.date(sale.date)),
                InfoRow(label: 'Pagamento', value: sale.paymentMethod),
                if (sale.notes != null)
                  InfoRow(label: 'Observação', value: sale.notes!),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Status do pedido'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in SaleStatus.values)
                ChoiceChip(
                  label: Text(StatusLabels.sale(status)),
                  selected: sale.status == status,
                  showCheckmark: false,
                  onSelected: sale.status == SaleStatus.cancelled
                      ? null
                      : (_) => _changeStatus(context, status),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Itens'),
          const SizedBox(height: 8),
          DsCard(
            child: Column(
              children: [
                for (var i = 0; i < sale.items.length; i++) ...[
                  if (i > 0) const Divider(),
                  _ItemRow(item: sale.items[i]),
                ],
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Divider(),
                ),
                InfoRow(
                  label: 'Subtotal',
                  value: Formatters.currency(sale.subtotal),
                ),
                InfoRow(
                  label: 'Total do pedido',
                  value: Formatters.currency(sale.total),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context, SaleStatus status) async {
    try {
      await context.read<ErpController>().sales.updateStatus(saleId, status);
      if (context.mounted) {
        showErpMessage(
          context,
          'Status atualizado para ${StatusLabels.sale(status)}.',
        );
      }
    } catch (error) {
      if (context.mounted) showErpError(context, error);
    }
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final SaleItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.productName,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                '${item.quantity} × ${Formatters.currency(item.unitPrice)}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const Spacer(),
              Text(
                Formatters.currency(item.total),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
