import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_result.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/search_field.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/services/erp_controller.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _search = TextEditingController();
  int _filter = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final erp = context.watch<ErpController>();
    final filters = ['Todos', 'Estoque baixo', ...erp.products.categories];
    final filter = _filter.clamp(0, filters.length - 1);
    final lowStockOnly = filter == 1;
    final category = filter <= 1 ? null : filters[filter];
    final products = erp.products.search(
      _search.text,
      category: category,
      lowStockOnly: lowStockOnly,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              SearchField(
                controller: _search,
                hintText: 'Buscar SKU, nome ou fornecedor',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              FilterChipBar(
                labels: filters,
                selectedIndex: filter,
                onSelected: (index) => setState(() => _filter = index),
              ),
            ],
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? const EmptyResult(message: 'Nenhum produto encontrado.')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: products.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final product = products[index];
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
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${product.sku} · ${product.category}\nEstoque: ${product.stock} ${product.unit}',
                        ),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Formatters.currency(product.price),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            StatusChip(
                              label: product.isLowStock
                                  ? 'Estoque baixo'
                                  : 'Disponível',
                              tone: product.isLowStock
                                  ? StatusTone.warning
                                  : StatusTone.success,
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ProductDetailScreen(productId: product.id),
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
