import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../products/product_repository.dart';
import 'sales_repository.dart';

typedef CartRow = ({
  int id,
  String name,
  String sku,
  int price,
  int quantity,
  int? stock,
});
CartRow _row(ProductDetails p, int quantity) => (
  id: p.id,
  name: p.name,
  sku: p.sku,
  price: p.sellingPriceMinor,
  quantity: quantity,
  stock: p.isActive ? p.onHand : 0,
);

class CartViewModel extends ChangeNotifier {
  final SalesRepository sales;
  final ProductRepository products;
  final int member;
  CartViewModel(this.sales, this.products, this.member) {
    try {
      final raw = sales.pending(member);
      if (raw == null) return;
      final data = jsonDecode(raw);
      final command = SaleCommand.fromJson(data['command']);
      for (final l in command.lines) {
        final label = data['labels'][l.productId.toString()];
        _rows[l.productId] = (
          id: l.productId,
          name: label[0],
          sku: label[1],
          price: l.expectedUnitPriceMinor,
          quantity: l.quantity,
          stock: null,
        );
      }
      _pending = raw;
    } catch (_) {
      _blocked = true;
      _message =
          'Recovery data unavailable. Check browser storage before recording sales.';
    }
  }

  final _rows = <int, CartRow>{};
  List<CartRow> get rows => List.unmodifiable(_rows.values);
  String? _pending, _message;
  bool _busy = false, _disposed = false, _blocked = false;
  SaleDetails? _receipt;
  SaleDetails? get receipt => _receipt;
  bool get busy => _busy;
  bool get uncertain => _pending != null && !busy;
  bool get locked => _blocked || busy || _pending != null;
  String? get message => _message;
  int get total => _rows.values.fold(0, (sum, r) => sum + r.quantity * r.price);
  String? get validation {
    if (_rows.isEmpty) return 'Add a product to start.';
    for (final r in rows) {
      if (r.stock == null) {
        return 'Refresh product availability before submitting.';
      }
      if (r.quantity > r.stock!) {
        return '${r.name}: only ${r.stock} available. Reduce the quantity or remove this item.';
      }
    }
    if (total > 1000000000000) return 'Sale exceeds the permitted total.';
    return null;
  }

  void _show(String? text) {
    _message = text;
    if (!_disposed) notifyListeners();
  }

  void add(ProductDetails p) {
    if (locked || _disposed) return;
    if (!p.isActive || p.onHand <= 0) {
      return _show('This product is unavailable.');
    }
    final prior = _rows[p.id];
    if (prior == null && _rows.length >= 50) {
      return _show('Use at most 50 products.');
    }
    final n = (prior?.quantity ?? 0) + 1;
    if (n > 100000 || n > p.onHand) {
      return _show('Cannot add more units of ${p.name}.');
    }
    _rows[p.id] = _row(p, n);
    _show(
      prior != null && prior.price != p.sellingPriceMinor
          ? 'Price changed. Review the new estimate.'
          : null,
    );
  }

  void remove(int id) {
    if (locked || _disposed) return;
    _rows.remove(id);
    _show(null);
  }

  String? quantityError(String text) {
    final n = int.tryParse(text);
    return !RegExp(r'^[0-9]{1,6}$').hasMatch(text) ||
            n == null ||
            n < 1 ||
            n > 100000
        ? 'Enter 1–100,000 units.'
        : null;
  }

  void quantity(int id, int n) {
    if (locked || _disposed) return;
    if (quantityError('$n') case final error?) return _show(error);
    final r = _rows[id]!;
    _rows[id] = (
      id: id,
      name: r.name,
      sku: r.sku,
      price: r.price,
      stock: r.stock,
      quantity: n,
    );
    _show(null);
  }

  String _freeze() => jsonEncode({
    'command': SaleCommand(
      requestId: const Uuid().v4(),
      lines: [
        for (final r in rows)
          CartLineInput(
            productId: r.id,
            quantity: r.quantity,
            expectedUnitPriceMinor: r.price,
          ),
      ],
    ).toJson(),
    'labels': {
      for (final r in rows) r.id.toString(): [r.name, r.sku],
    },
  });

  Future<bool> _refresh({required bool update}) async {
    var failed = false;
    final snapshot = rows;
    // Limit simultaneous RPCs even on a full fifty-item cart.
    for (var i = 0; i < snapshot.length && !_disposed; i += 5) {
      await Future.wait(
        snapshot.skip(i).take(5).map((r) async {
          try {
            final p = await products.get(r.id);
            if (update) _rows[r.id] = _row(p, r.quantity);
          } on CatalogFailure {
            failed = true;
            if (update) {
              _rows[r.id] = (
                id: r.id,
                name: r.name,
                sku: r.sku,
                price: r.price,
                stock: null,
                quantity: r.quantity,
              );
            }
          }
        }),
      );
    }
    return failed;
  }

  Future<void> refresh() async {
    if (locked || _disposed) return;
    _busy = true;
    _show(null);
    final failed = await _refresh(update: true);
    _busy = false;
    _show(
      failed
          ? 'Some items could not be refreshed. Retry or remove them.'
          : null,
    );
  }

  /// Called only from the confirmation dialog. Decode a new DTO each time so
  /// mutable generated objects can never change the saved intent.
  Future<void> confirm() async {
    if (_busy || _blocked || _disposed) return;
    final retry = _pending != null;
    if (!retry && validation != null) return _show(validation);
    final raw = _pending ?? _freeze();
    try {
      sales.save(member, raw);
    } catch (_) {
      return _show(
        'Cannot preserve this request. Nothing sent. Check recovery storage.',
      );
    }
    _pending = raw;
    _busy = true;
    _show(null);
    String? feedback;
    try {
      final result = await sales.create(
        SaleCommand.fromJson(jsonDecode(raw)['command']),
      );
      _receipt = result;
      _clear(raw);
      final failed = await _refresh(update: false);
      _rows.clear();
      if (failed) feedback = 'Sale confirmed. Refresh Products to check stock.';
    } on SalesFailure catch (e) {
      feedback = e.message;
      if (!e.unknown && !(retry && e.denied)) {
        _clear(raw);
        if (!e.denied) {
          final failed = await _refresh(update: true);
          feedback = failed
              ? '${e.message} Some products are unavailable. Retry refresh or remove them.'
              : '${e.message} Review refreshed prices and quantities before confirming again.';
        }
      }
    }
    _busy = false;
    _show(
      _blocked
          ? 'Recovery storage could not be cleared. Check history before continuing.'
          : feedback,
    );
  }

  void _clear(String raw) {
    try {
      sales.clear(member, raw);
    } catch (_) {
      _blocked = true;
    }
    _pending = null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
