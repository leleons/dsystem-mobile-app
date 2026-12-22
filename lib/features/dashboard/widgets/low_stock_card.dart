import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ds_card.dart';
import '../../../data/models/product.dart';
import '../../products/product_detail_screen.dart';

class LowStockCard extends StatelessWidget {
  const LowStockCard({
    super.key,
    required this.products,
    required this.totalStock,
    required this.inventoryValue,
  });

  final List<Product> products;
  final int totalStock;
  final double inventoryValue;

  @override
  Widget build(BuildContext context) {
    return DsCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estoque baixo',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${products.length} itens abaixo do mínimo · $totalStock un. · ${Formatters.currency(inventoryValue)}',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          for (final product in products)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                product.name,
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                '${product.sku} · mín. ${product.minStock} ${product.unit}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              trailing: Text(
                '${product.stock}',
                style: const TextStyle(
                  color: AppColors.danger,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProductDetailScreen(productId: product.id),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
