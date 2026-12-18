import 'package:flutter/foundation.dart';
import 'product_repository.dart';

String rupees(int paise) =>
    '${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';

int? parsePaise(String value) {
  final match = RegExp(r'^(\d{1,7})(?:\.(\d{1,2}))?$').firstMatch(value.trim());
  if (match == null) return null;
  final result =
      int.parse(match[1]!) * 100 + int.parse((match[2] ?? '').padRight(2, '0'));
  return result <= 100000000 ? result : null;
}

class ProductFormViewModel extends ChangeNotifier {
  final ProductRepository _repo;
  final ProductDetails? product;
  ProductFormViewModel(this._repo, this.product);
  bool _busy = false, _disposed = false;
  bool get busy => _busy;
  String? _error;
  String? get error => _error;

  Future<bool> submit(ProductInput input) async {
    if (_disposed || _busy) return false;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await _repo.save(input, id: product?.id);
      return true;
    } on CatalogFailure catch (e) {
      _error = e.message;
      return false;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
