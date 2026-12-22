import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../core/status_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_result.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/search_field.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/mock/mock_repository.dart';
import '../../data/models/customer.dart';
import 'customer_detail_screen.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _search = TextEditingController();
  int _filter = 0;

  static const _filters = ['Todos', 'Ativos', 'Inativos', 'Bloqueados'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Customer> get _visible {
    final query = _search.text.trim().toLowerCase();
    return MockRepository.instance.customers.where((customer) {
      final matchesFilter = switch (_filter) {
        1 => customer.status == CustomerStatus.active,
        2 => customer.status == CustomerStatus.inactive,
        3 => customer.status == CustomerStatus.blocked,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return customer.name.toLowerCase().contains(query) ||
          customer.tradeName.toLowerCase().contains(query) ||
          customer.document.contains(query) ||
          customer.city.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final customers = _visible;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              SearchField(
                controller: _search,
                hintText: 'Buscar nome, CNPJ ou cidade',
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
          child: customers.isEmpty
              ? const EmptyResult(message: 'Nenhum cliente encontrado.')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: customers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final customer = customers[index];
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
                        leading: CircleAvatar(
                          backgroundColor: AppColors.accentMuted,
                          foregroundColor: AppColors.white,
                          child: Text(
                            customer.initials,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        title: Text(
                          customer.tradeName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${customer.location} · ${customer.segment}\nSaldo: ${Formatters.currency(customer.openBalance)}',
                        ),
                        isThreeLine: true,
                        trailing: StatusChip(
                          label: StatusLabels.customer(customer.status),
                          tone: StatusLabels.customerTone(customer.status),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  CustomerDetailScreen(customer: customer),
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
