import '../../core/errors.dart';
import '../models/financial_entry.dart';
import '../models/sale.dart';
import 'erp_controller.dart';

class SaleDraftItem {
  const SaleDraftItem({
    required this.productId,
    required this.quantity,
  });

  final String productId;
  final int quantity;
}

class SaleService {
  SaleService(this._erp);

  final ErpController _erp;

  static const paymentMethods = [
    'PIX',
    'Boleto 28 dias',
    'Cartão 3x',
    'Transferência',
    'Duplicata 21/42',
  ];

  List<Sale> search(String query, {SaleStatus? status}) {
    final text = query.trim().toLowerCase();
    return _erp.saleList.where((sale) {
      if (status != null && sale.status != status) return false;
      if (text.isEmpty) return true;
      return sale.number.toLowerCase().contains(text) ||
          sale.customerName.toLowerCase().contains(text);
    }).toList();
  }

  Sale create({
    required String customerId,
    required String paymentMethod,
    required List<SaleDraftItem> items,
    String? notes,
    SaleStatus status = SaleStatus.pending,
  }) {
    final customer = _erp.customerById(customerId);
    if (customer == null) throw ErpException('Selecione um cliente válido.');
    if (paymentMethod.trim().isEmpty) {
      throw ErpException('Informe a forma de pagamento.');
    }
    if (items.isEmpty) throw ErpException('Adicione pelo menos um produto.');
    if (status == SaleStatus.cancelled) {
      throw ErpException('Um pedido novo não pode nascer cancelado.');
    }

    final saleItems = <SaleItem>[];
    final stockChanges = <String, int>{};

    for (final draft in items) {
      if (draft.quantity < 1) {
        throw ErpException('Quantidade deve ser pelo menos 1.');
      }
      final product = _erp.productById(draft.productId);
      if (product == null) {
        throw ErpException('Produto não encontrado no pedido.');
      }
      final already = stockChanges[product.id] ?? 0;
      final needed = already + draft.quantity;
      if (product.stock < needed) {
        throw ErpException(
          'Estoque insuficiente para ${product.name} (disponível: ${product.stock}).',
        );
      }
      stockChanges[product.id] = needed;
      saleItems.add(
        SaleItem(
          productId: product.id,
          productName: product.name,
          quantity: draft.quantity,
          unitPrice: product.price,
        ),
      );
    }

    final sale = Sale(
      id: _erp.nextId('s'),
      number: _nextNumber(),
      customerId: customer.id,
      customerName: customer.name,
      date: _erp.now,
      status: status,
      paymentMethod: paymentMethod.trim(),
      items: saleItems,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
    );

    _applyStockDelta(stockChanges, increase: false);
    _erp.replaceSales([sale, ..._erp.saleList]);
    if (status == SaleStatus.billed || status == SaleStatus.delivered) {
      _ensureReceivable(sale);
    }
    _erp.commit();
    return sale;
  }

  Sale updateStatus(String id, SaleStatus status) {
    final current = _erp.saleById(id);
    if (current == null) throw ErpException('Pedido não encontrado.');
    if (current.status == status) return current;
    if (current.status == SaleStatus.cancelled) {
      throw ErpException('Pedido cancelado não pode mudar de status.');
    }

    if (status == SaleStatus.cancelled) {
      _restoreStock(current);
      _cancelReceivable(current.id);
    } else if (status == SaleStatus.billed || status == SaleStatus.delivered) {
      _ensureReceivable(current.copyWith(status: status));
    }

    final updated = current.copyWith(status: status);
    _erp.replaceSales([
      for (final sale in _erp.saleList)
        if (sale.id == id) updated else sale,
    ]);
    _erp.commit();
    return updated;
  }

  String _nextNumber() {
    final year = _erp.now.year;
    var max = 0;
    final prefix = 'PV-$year-';
    for (final sale in _erp.saleList) {
      if (!sale.number.startsWith(prefix)) continue;
      final n = int.tryParse(sale.number.substring(prefix.length)) ?? 0;
      if (n > max) max = n;
    }
    return '$prefix${(max + 1).toString().padLeft(4, '0')}';
  }

  void _applyStockDelta(Map<String, int> quantities, {required bool increase}) {
    _erp.replaceProducts([
      for (final product in _erp.productList)
        if (quantities.containsKey(product.id))
          product.copyWith(
            stock: increase
                ? product.stock + quantities[product.id]!
                : product.stock - quantities[product.id]!,
          )
        else
          product,
    ]);
  }

  void _restoreStock(Sale sale) {
    final qty = <String, int>{};
    for (final item in sale.items) {
      qty[item.productId] = (qty[item.productId] ?? 0) + item.quantity;
    }
    _applyStockDelta(qty, increase: true);
  }

  void _ensureReceivable(Sale sale) {
    final exists = _erp.financeList.any((entry) => entry.saleId == sale.id);
    if (exists) return;
    final due = sale.date.add(const Duration(days: 28));
    final entry = FinancialEntry(
      id: _erp.nextId('f'),
      description: 'NF-e ${sale.number} — ${sale.customerName}',
      counterpart: sale.customerName,
      type: FinanceType.receivable,
      status: FinanceStatus.open,
      amount: sale.total,
      dueDate: due,
      category: 'Vendas',
      document: sale.number,
      customerId: sale.customerId,
      saleId: sale.id,
    );
    _erp.replaceFinance([entry, ..._erp.financeList]);
  }

  void _cancelReceivable(String saleId) {
    _erp.replaceFinance([
      for (final entry in _erp.financeList)
        if (entry.saleId != saleId) entry,
    ]);
  }
}
