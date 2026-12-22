import '../../core/errors.dart';
import '../models/financial_entry.dart';
import '../models/product.dart';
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

  Future<Sale> create({
    required String customerId,
    required String paymentMethod,
    required List<SaleDraftItem> items,
    String? notes,
    SaleStatus status = SaleStatus.pending,
  }) {
    return _erp.mutate(() async {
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

      final created = await _erp.salesRepo.create(sale);
      await _applyStockDelta(stockChanges, increase: false);
      _erp.replaceSales([created, ..._erp.saleList]);
      if (status == SaleStatus.billed || status == SaleStatus.delivered) {
        await _ensureReceivable(created);
      }
      await _erp.persistCache();
      return created;
    });
  }

  Future<Sale> updateStatus(String id, SaleStatus status) {
    return _erp.mutate(() async {
      final current = _erp.saleById(id);
      if (current == null) throw ErpException('Pedido não encontrado.');
      if (current.status == status) return current;
      if (current.status == SaleStatus.cancelled) {
        throw ErpException('Pedido cancelado não pode mudar de status.');
      }

      if (status == SaleStatus.cancelled) {
        await _restoreStock(current);
        await _cancelReceivable(current.id);
      } else if (status == SaleStatus.billed || status == SaleStatus.delivered) {
        await _ensureReceivable(current.copyWith(status: status));
      }

      final updated = current.copyWith(status: status);
      final saved = await _erp.salesRepo.update(updated);
      _erp.replaceSales([
        for (final sale in _erp.saleList)
          if (sale.id == id) saved else sale,
      ]);
      await _erp.persistCache();
      return saved;
    });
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

  Future<void> _applyStockDelta(
    Map<String, int> quantities, {
    required bool increase,
  }) async {
    final next = <Product>[];
    for (final product in _erp.productList) {
      if (!quantities.containsKey(product.id)) {
        next.add(product);
        continue;
      }
      final updated = product.copyWith(
        stock: increase
            ? product.stock + quantities[product.id]!
            : product.stock - quantities[product.id]!,
      );
      next.add(await _erp.productsRepo.update(updated));
    }
    _erp.replaceProducts(next);
  }

  Future<void> _restoreStock(Sale sale) async {
    final qty = <String, int>{};
    for (final item in sale.items) {
      qty[item.productId] = (qty[item.productId] ?? 0) + item.quantity;
    }
    await _applyStockDelta(qty, increase: true);
  }

  Future<void> _ensureReceivable(Sale sale) async {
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
    final created = await _erp.financeRepo.create(entry);
    _erp.replaceFinance([created, ..._erp.financeList]);
  }

  Future<void> _cancelReceivable(String saleId) async {
    final removed = _erp.financeList.where((entry) => entry.saleId == saleId);
    for (final entry in removed) {
      await _erp.financeRepo.delete(entry.id);
    }
    _erp.replaceFinance([
      for (final entry in _erp.financeList)
        if (entry.saleId != saleId) entry,
    ]);
  }
}
