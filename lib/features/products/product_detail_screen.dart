import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme/app_colors.dart';
import '../../core/ui_feedback.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/services/erp_controller.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final product = context.watch<ErpController>().productById(productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Produto')),
        body: const Center(child: Text('Produto não encontrado.')),
      );
    }

    final ratio = product.minStock == 0
        ? 1.0
        : (product.stock / (product.minStock * 3)).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produto'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductFormScreen(productId: product.id),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Excluir',
            onPressed: () => _delete(context),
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
                        product.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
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
                if (product.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(color: AppColors.muted, height: 1.4),
                  ),
                ],
                const SizedBox(height: 8),
                InfoRow(label: 'SKU', value: product.sku),
                InfoRow(label: 'Categoria', value: product.category),
                InfoRow(label: 'Unidade', value: product.unit),
                InfoRow(label: 'Fornecedor', value: product.supplier),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  label: 'Preço de venda',
                  value: Formatters.currency(product.price),
                ),
                InfoRow(
                  label: 'Custo',
                  value: Formatters.currency(product.cost),
                ),
                InfoRow(
                  label: 'Margem',
                  value: Formatters.percentPlain(product.marginPercent),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                InfoRow(
                  label: 'Estoque atual',
                  value: '${product.stock} ${product.unit}',
                ),
                InfoRow(
                  label: 'Estoque mínimo',
                  value: '${product.minStock} ${product.unit}',
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    backgroundColor: AppColors.navyMid,
                    color: product.isLowStock
                        ? AppColors.warning
                        : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await confirmAction(
      context,
      title: 'Excluir produto',
      message: 'O item será removido do catálogo local.',
      confirmLabel: 'Excluir',
    );
    if (!confirmed || !context.mounted) return;
    try {
      final messenger = ScaffoldMessenger.of(context);
      await context.read<ErpController>().products.delete(productId);
      if (!context.mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Produto excluído.')),
      );
    } catch (error) {
      if (context.mounted) showErpError(context, error);
    }
  }
}
