import 'package:flutter/foundation.dart';
import '../products/product_repository.dart';
import 'inventory_repository.dart';

/// The v0.1 workspace is constrained to Asia/Kolkata. No device-local dates.
const indiaOffset = Duration(hours: 5, minutes: 30);
DateTime storeMidnightUtc(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).subtract(indiaOffset);

typedef MovementRow = ({MovementResult movement, ProductDetails product});

class InventoryHistoryViewModel extends ChangeNotifier {
  final InventoryRepository inventory;
  final ProductRepository products;
  InventoryHistoryViewModel(this.inventory, this.products);
  static const pageSize = 10;
  int _revision = 0;
  bool _disposed = false;
  List<MovementRow>? _rows;
  List<MovementRow>? get rows => _rows;
  String? _error;
  String? get error => _error;
  ProductDetails? _product;
  ProductDetails? get product => _product;
  DateTime? _start, _end;
  DateTime? get start => _start;
  DateTime? get end => _end;
  int _offset = 0;
  int get offset => _offset;
  bool _more = false;
  bool get hasMore => _more;

  Future<void> selectProduct(ProductDetails? product) {
    _product = product;
    return load(offset: 0);
  }

  Future<void> dates(DateTime? start, DateTime? end) {
    _start = start;
    _end = end;
    return load(offset: 0);
  }

  Future<void> load({int? offset}) async {
    if (_disposed) return;
    final revision = ++_revision;
    _offset = offset ?? _offset;
    _rows = null;
    _error = null;
    _more = false;
    notifyListeners();
    try {
      final page = await inventory.history(
        MovementQuery(
          productId: _product?.id,
          from: _start == null ? null : storeMidnightUtc(_start!),
          until: _end == null
              ? null
              : storeMidnightUtc(_end!).add(const Duration(days: 1)),
          offset: _offset,
          limit: pageSize,
        ),
      );
      if (revision != _revision) return;
      // The history API returns IDs. Resolve at most one page of unique
      // products, including archived rows, without caching across sessions.
      final ids = page.items.map((m) => m.productId).toSet();
      final details = await Future.wait(ids.map(products.get));
      if (revision != _revision) return;
      final byId = {for (final p in details) p.id: p};
      _rows = List.unmodifiable(
        page.items.map((m) => (movement: m, product: byId[m.productId]!)),
      );
      _more = page.hasMore;
    } on InventoryFailure catch (e) {
      if (revision == _revision) _error = e.message;
    } on CatalogFailure catch (e) {
      if (revision == _revision) _error = e.message;
    }
    if (revision == _revision) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    super.dispose();
  }
}
