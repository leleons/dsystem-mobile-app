import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/parsers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/ui_feedback.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/customer.dart';
import '../../data/models/product.dart';
import '../../data/services/erp_controller.dart';
import '../../data/services/sale_service.dart';
import '../../data/validators/sale_validators.dart';

class SaleFormScreen extends StatefulWidget {
  const SaleFormScreen({super.key});

  @override
  State<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends State<SaleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _customerId;
  String _paymentMethod = SaleService.paymentMethods.first;
  final _notes = TextEditingController();
  final _items = <SaleDraftItem>[];
  bool _saving = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  double _subtotal(ErpController erp) {
    var total = 0.0;
    for (final item in _items) {
      final product = erp.productById(item.productId);
      if (product != null) total += product.price * item.quantity;
    }
    return total;
  }

  Future<void> _addItem() async {
    final erp = context.read<ErpController>();
    final products = erp.productList.where((p) => p.stock > 0).toList();
    if (products.isEmpty) {
      showErpMessage(context, 'Não há produtos com estoque disponível.');
      return;
    }

    Product? selected = products.first;
    final qty = TextEditingController(text: '1');
    final added = await showDialog<SaleDraftItem>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Adicionar produto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Product>(
                // ignore: deprecated_member_use
                value: selected,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Produto'),
                items: [
                  for (final product in products)
                    DropdownMenuItem(
                      value: product,
                      child: Text(
                        '${product.name} (${product.stock} ${product.unit})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => selected = value,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: qty,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantidade'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final quantity = Parsers.integer(qty.text) ?? 0;
                final error = SaleValidators.quantity(qty.text);
                if (error != null || selected == null) {
                  showErpMessage(context, error ?? 'Selecione um produto.');
                  return;
                }
                Navigator.pop(
                  context,
                  SaleDraftItem(productId: selected!.id, quantity: quantity),
                );
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );
    qty.dispose();
    if (added == null) return;
    setState(() {
      final index = _items.indexWhere((item) => item.productId == added.productId);
      if (index >= 0) {
        final current = _items[index];
        _items[index] = SaleDraftItem(
          productId: current.productId,
          quantity: current.quantity + added.quantity,
        );
      } else {
        _items.add(added);
      }
    });
  }

  Future<void> _save() async {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final itemsError = SaleValidators.items(_items.length);
    if (itemsError != null) {
      showErpMessage(context, itemsError);
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<ErpController>().sales.create(
        customerId: _customerId!,
        paymentMethod: _paymentMethod,
        items: List.of(_items),
        notes: _notes.text,
      );
      if (!mounted) return;
      showErpMessage(context, 'Pedido registrado.');
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showErpError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final erp = context.watch<ErpController>();
    final customers = erp.customerList
        .where((c) => c.status == CustomerStatus.active)
        .toList();
    final subtotal = _subtotal(erp);

    return Scaffold(
      appBar: AppBar(title: const Text('Novo pedido')),
      body: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: _customerId,
              isExpanded: true,
              validator: SaleValidators.customer,
              decoration: const InputDecoration(labelText: 'Cliente'),
              items: [
                for (final customer in customers)
                  DropdownMenuItem(
                    value: customer.id,
                    child: Text(
                      customer.tradeName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _customerId = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: _paymentMethod,
              decoration: const InputDecoration(
                labelText: 'Forma de pagamento',
              ),
              items: [
                for (final method in SaleService.paymentMethods)
                  DropdownMenuItem(value: method, child: Text(method)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _paymentMethod = value);
              },
            ),
            const SizedBox(height: 16),
            SectionHeader(
              title: 'Itens',
              actionLabel: 'Adicionar',
              onAction: _addItem,
            ),
            const SizedBox(height: 8),
            if (_items.isEmpty)
              const DsCard(
                child: Text(
                  'Nenhum produto adicionado.',
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else
              DsCard(
                child: Column(
                  children: [
                    for (var i = 0; i < _items.length; i++) ...[
                      if (i > 0) const Divider(),
                      _DraftItemRow(
                        item: _items[i],
                        product: erp.productById(_items[i].productId),
                        onRemove: () => setState(() => _items.removeAt(i)),
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Divider(),
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Subtotal',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                        Text(
                          Formatters.currency(subtotal),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          Formatters.currency(subtotal),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Observações'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Registrar pedido'),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DraftItemRow extends StatelessWidget {
  const _DraftItemRow({
    required this.item,
    required this.product,
    required this.onRemove,
  });

  final SaleDraftItem item;
  final Product? product;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final price = product?.price ?? 0;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product?.name ?? item.productId,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '${item.quantity} × ${Formatters.currency(price)}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Text(
          Formatters.currency(price * item.quantity),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        IconButton(
          tooltip: 'Remover',
          onPressed: onRemove,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
