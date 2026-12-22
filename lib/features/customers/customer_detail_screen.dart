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
import '../../data/services/erp_controller.dart';
import '../sales/sale_detail_screen.dart';
import 'customer_form_screen.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context) {
    final erp = context.watch<ErpController>();
    final customer = erp.customerById(customerId);
    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cliente')),
        body: const Center(child: Text('Cliente não encontrado.')),
      );
    }

    final sales = erp.salesForCustomer(customer.id);
    final available = customer.creditLimit - customer.openBalance;

    return Scaffold(
      appBar: AppBar(
        title: Text(customer.tradeName),
        actions: [
          IconButton(
            tooltip: 'Editar',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CustomerFormScreen(customerId: customer.id),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Excluir',
            onPressed: () => _delete(context, erp),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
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
                  label: 'CPF/CNPJ',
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
                        builder: (_) => SaleDetailScreen(saleId: sale.id),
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

  Future<void> _delete(BuildContext context, ErpController erp) async {
    final confirmed = await confirmAction(
      context,
      title: 'Excluir cliente',
      message: 'Esta ação remove o cadastro localmente.',
      confirmLabel: 'Excluir',
    );
    if (!confirmed || !context.mounted) return;
    try {
      final messenger = ScaffoldMessenger.of(context);
      await erp.customers.delete(customerId);
      if (!context.mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Cliente excluído.')),
      );
    } catch (error) {
      if (context.mounted) showErpError(context, error);
    }
  }
}
