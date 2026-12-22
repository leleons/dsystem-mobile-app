import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/status_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_result.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/search_field.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/sale.dart';
import '../../data/services/erp_controller.dart';
import 'sale_detail_screen.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _search = TextEditingController();
  int _filter = 0;

  static const _filters = [
    'Todos',
    'Faturados',
    'Pendentes',
    'Entregues',
    'Cancelados',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  SaleStatus? get _statusFilter => switch (_filter) {
    1 => SaleStatus.billed,
    2 => SaleStatus.pending,
    3 => SaleStatus.delivered,
    4 => SaleStatus.cancelled,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final sales = context.watch<ErpController>().sales.search(
      _search.text,
      status: _statusFilter,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              SearchField(
                controller: _search,
                hintText: 'Buscar pedido ou cliente',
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
          child: sales.isEmpty
              ? const EmptyResult(message: 'Nenhuma venda encontrada.')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: sales.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final sale = sales[index];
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
                          sale.number,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${sale.customerName}\n${Formatters.date(sale.date)} · ${sale.items.length} ${sale.items.length == 1 ? 'item' : 'itens'}',
                        ),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Formatters.currency(sale.total),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            StatusChip(
                              label: StatusLabels.sale(sale.status),
                              tone: StatusLabels.saleTone(sale.status),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SaleDetailScreen(saleId: sale.id),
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
