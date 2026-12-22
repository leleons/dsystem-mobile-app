import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../core/status_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/mock/mock_repository.dart';
import '../../data/models/customer.dart';
import '../sales/sale_detail_screen.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final sales = MockRepository.instance.salesForCustomer(customer.id);
    final available = customer.creditLimit - customer.openBalance;

    return Scaffold(
      appBar: AppBar(title: Text(customer.tradeName)),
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
                        customer.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    StatusChip(
                      label: StatusLabels.customer(customer.status),
                      tone: StatusLabels.customerTone(customer.status),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InfoRow(
                  label: 'CNPJ',
                  value: customer.document,
                  icon: Icons.badge_outlined,
                ),
                InfoRow(
                  label: 'Segmento',
                  value: customer.segment,
                  icon: Icons.category_outlined,
                ),
                InfoRow(
                  label: 'Cidade',
                  value: customer.location,
                  icon: Icons.location_on_outlined,
                ),
                InfoRow(
                  label: 'E-mail',
                  value: customer.email,
                  icon: Icons.mail_outline,
                ),
                InfoRow(
                  label: 'Telefone',
                  value: customer.phone,
                  icon: Icons.phone_outlined,
                ),
                InfoRow(
                  label: 'Cliente desde',
                  value: Formatters.date(customer.since),
                  icon: Icons.event_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DsCard(
            child: Column(
              children: [
                InfoRow(
                  label: 'Limite de crédito',
                  value: Formatters.currency(customer.creditLimit),
                ),
                InfoRow(
                  label: 'Saldo em aberto',
                  value: Formatters.currency(customer.openBalance),
                ),
                InfoRow(
                  label: 'Crédito disponível',
                  value: Formatters.currency(available),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Pedidos recentes'),
          const SizedBox(height: 8),
          if (sales.isEmpty)
            const DsCard(
              child: Text(
                'Nenhum pedido registrado para este cliente.',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else
            ...sales.map(
              (sale) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DsCard(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SaleDetailScreen(sale: sale),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sale.number,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              Formatters.date(sale.date),
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        Formatters.currency(sale.total),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
