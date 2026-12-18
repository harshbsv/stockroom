import 'package:flutter/foundation.dart';
import '../products/product_repository.dart';
import 'inventory_repository.dart';
import 'pending_store.dart';

enum StockState { editing, sending, rejected, unknown, confirmed }

class StockReceiptViewModel extends StockFormViewModel {
  StockReceiptViewModel(
    super.inventory,
    super.products,
    super.member, {
    super.pending,
  }) : super(receipt: true);
  @override
  String? validateDelta(int value) => value < 1 || value > 100000
      ? 'Receive between 1 and 100,000 units.'
      : null;
}

class StockAdjustmentViewModel extends StockFormViewModel {
  StockAdjustmentViewModel(
    super.inventory,
    super.products,
    super.member, {
    super.pending,
  }) : super(receipt: false);
  @override
  String? validateDelta(int value) => value == 0 || value.abs() > 100000
      ? 'Use a nonzero change of up to 100,000 units.'
      : null;
}

/// Both commands share the same write-ahead journal and retry lifecycle.
abstract class StockFormViewModel extends ChangeNotifier {
  final InventoryRepository inventory;
  final ProductRepository products;
  final int member;
  final bool receipt;
  StockFormViewModel(
    this.inventory,
    this.products,
    this.member, {
    required this.receipt,
    StockIntent? pending,
  }) : _intent = pending,
       _state = pending == null ? StockState.editing : StockState.unknown;

  StockState _state;
  StockState get state => _state;
  bool get sending => _state == StockState.sending;
  bool get locked => _intent != null || _state == StockState.confirmed;
  StockIntent? _intent;
  StockIntent? get intent => _intent;
  ProductDetails? _product;
  ProductDetails? get product => _product;
  MovementResult? _result;
  MovementResult? get result => _result;
  String? _message;
  String? get message => _message;
  String _amount = '', _reason = '';
  String get amount => _amount;
  String get reason => _reason;
  bool _disposed = false;

  int? get delta => RegExp(r'^[+-]?\d{1,6}$').hasMatch(_amount)
      ? int.tryParse(_amount)
      : null;
  int? get preview =>
      _product == null || delta == null ? null : _product!.onHand + delta!;
  String? validateDelta(int value);

  void edit({ProductDetails? product, String? amount, String? reason}) {
    if (locked || _disposed) return;
    _product = product ?? _product;
    _amount = amount?.trim() ?? _amount;
    _reason = reason?.trim() ?? _reason;
    _message = null;
    _state = StockState.editing;
    notifyListeners();
  }

  String? _validate() {
    if (_product?.isActive != true) return 'Select an active product.';
    if (delta == null) return 'Enter a whole number of units.';
    final invalid = validateDelta(delta!);
    if (invalid != null) return invalid;
    if (!receipt && _reason.isEmpty) {
      return 'Enter a reason for this adjustment.';
    }
    if (_reason.length > 500) return 'Use at most 500 characters.';
    return null;
  }

  Future<void> submit() async {
    if (_disposed || sending || _state == StockState.confirmed) return;
    final retry = _intent != null;
    if (!retry) {
      _message = _validate();
      if (_message != null) {
        notifyListeners();
        return;
      }
    }
    final request =
        _intent ??
        StockIntent(
          productId: _product!.id,
          label: '${_product!.name} · ${_product!.sku}',
          receipt: receipt,
          delta: delta!,
          reason: _reason,
        );
    try {
      inventory.store.save(member, request);
    } catch (_) {
      _message =
          'Could not save recovery details. Nothing was sent. Check browser storage.';
      notifyListeners();
      return;
    }
    _intent = request;
    _state = StockState.sending;
    _message = null;
    notifyListeners();
    try {
      _result = await inventory.submit(request);
    } on InventoryFailure catch (e) {
      _message = e.message;
      // A later denial cannot establish the outcome of an earlier attempt.
      if (e.uncertain || (retry && !e.rejectedByLedger)) {
        _state = StockState.unknown;
      } else {
        _clear(request);
        _state = StockState.rejected;
      }
      if (!_disposed) notifyListeners();
      return;
    }
    _clear(request);
    // A replay returns the original balance, which may already be stale.
    _product = null;
    if (!_disposed) {
      try {
        _product = await products.get(request.productId);
      } on CatalogFailure {
        _message =
            'Movement confirmed. Refresh Products to check current stock.';
      }
    }
    _state = StockState.confirmed;
    if (!_disposed) notifyListeners();
  }

  void _clear(StockIntent request) {
    try {
      inventory.store.clear(member, request.requestId);
      _intent = null;
    } catch (_) {
      _message =
          'Could not clear recovery details. Check browser storage before continuing.';
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
