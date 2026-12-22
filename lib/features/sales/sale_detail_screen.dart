import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../core/status_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/sale.dart';

class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key, required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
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
