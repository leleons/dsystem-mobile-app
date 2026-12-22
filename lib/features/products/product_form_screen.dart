import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/parsers.dart';
import '../../core/ui_feedback.dart';
import '../../data/services/erp_controller.dart';
import '../../data/validators/product_validators.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.productId});

  final String? productId;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _sku = TextEditingController();
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _unit = TextEditingController(text: 'UN');
  final _price = TextEditingController();
  final _cost = TextEditingController();
  final _stock = TextEditingController();
  final _minStock = TextEditingController();
  final _supplier = TextEditingController();
  final _description = TextEditingController();
  bool _saving = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  bool get _isEditing => widget.productId != null;

  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      final product = context.read<ErpController>().productById(
        widget.productId!,
      );
      if (product != null) {
        _sku.text = product.sku;
        _name.text = product.name;
        _category.text = product.category;
        _unit.text = product.unit;
        _price.text = product.price.toStringAsFixed(2).replaceAll('.', ',');
        _cost.text = product.cost.toStringAsFixed(2).replaceAll('.', ',');
        _stock.text = '${product.stock}';
        _minStock.text = '${product.minStock}';
        _supplier.text = product.supplier;
        _description.text = product.description;
      }
    }
  }

  @override
  void dispose() {
    _sku.dispose();
    _name.dispose();
    _category.dispose();
    _unit.dispose();
    _price.dispose();
    _cost.dispose();
    _stock.dispose();
    _minStock.dispose();
    _supplier.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final erp = context.read<ErpController>();
      final price = Parsers.decimal(_price.text) ?? 0;
      final cost = Parsers.decimal(_cost.text) ?? 0;
      final stock = Parsers.integer(_stock.text) ?? 0;
      final minStock = Parsers.integer(_minStock.text) ?? 0;
      if (_isEditing) {
        await erp.products.update(
          widget.productId!,
          sku: _sku.text,
          name: _name.text,
          category: _category.text,
          unit: _unit.text,
          price: price,
          cost: cost,
          stock: stock,
          minStock: minStock,
          supplier: _supplier.text,
          description: _description.text,
        );
      } else {
        await erp.products.create(
          sku: _sku.text,
          name: _name.text,
          category: _category.text,
          unit: _unit.text,
          price: price,
          cost: cost,
          stock: stock,
          minStock: minStock,
          supplier: _supplier.text,
          description: _description.text,
        );
      }
      if (!mounted) return;
      showErpMessage(
        context,
        _isEditing ? 'Produto atualizado.' : 'Produto cadastrado.',
      );
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showErpError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar produto' : 'Novo produto'),
      ),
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
            TextFormField(
              controller: _sku,
              textInputAction: TextInputAction.next,
              validator: ProductValidators.sku,
              decoration: const InputDecoration(labelText: 'SKU'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              validator: ProductValidators.name,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _category,
              textInputAction: TextInputAction.next,
              validator: ProductValidators.category,
              decoration: const InputDecoration(labelText: 'Categoria'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _unit,
              textInputAction: TextInputAction.next,
              validator: ProductValidators.unit,
              decoration: const InputDecoration(labelText: 'Unidade'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              validator: ProductValidators.price,
              decoration: const InputDecoration(labelText: 'Preço de venda'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cost,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              validator: ProductValidators.cost,
              decoration: const InputDecoration(labelText: 'Custo'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: ProductValidators.stock,
                    decoration: const InputDecoration(
                      labelText: 'Estoque atual',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _minStock,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: ProductValidators.minStock,
                    decoration: const InputDecoration(
                      labelText: 'Estoque mínimo',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _supplier,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Fornecedor'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Descrição'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isEditing ? 'Salvar alterações' : 'Cadastrar'),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}
