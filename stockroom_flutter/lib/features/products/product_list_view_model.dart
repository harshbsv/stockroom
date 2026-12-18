import 'dart:async';
import 'package:flutter/foundation.dart';
import 'product_repository.dart';

class ProductListViewModel extends ChangeNotifier {
  final ProductRepository _repo;
  ProductListViewModel(this._repo, {String initialQuery = ''})
    : _query = initialQuery;
  static const pageSize = 10;
  Timer? _timer;
  int _revision = 0;
  bool _disposed = false;
  String _query;
  ProductStatus _status = ProductStatus.active;
  ProductStatus get status => _status;
  ProductCategory? _category;
  ProductCategory? get category => _category;
  int _offset = 0;
  int get offset => _offset;
  ProductPage? _page;
  ProductPage? get page => _page;
  String? _error;
  String? get error => _error;
  bool _saving = false;
  bool get busy => _saving || (_page == null && _error == null);

  void search(String text) {
    _query = text.trim();
    _offset = 0;
    _revision++;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 300), load);
  }

  void filter(ProductStatus status, ProductCategory? category) {
    _status = status;
    _category = category;
    _offset = 0;
    load();
  }

  Future<void> load({int? offset}) async {
    if (_disposed) return;
    _timer?.cancel();
    final revision = ++_revision;
    _offset = offset ?? _offset;
    _error = null;
    _page = null;
    notifyListeners();
    try {
      final next = await _repo.list(
        _query,
        _category,
        _status,
        _offset,
        pageSize,
      );
      if (revision != _revision) return;
      if (next.items.isEmpty && _offset > 0) {
        await load(offset: 0);
        return;
      }
      _page = next;
    } on CatalogFailure catch (e) {
      if (revision != _revision) return;
      _error = e.message;
    }
    notifyListeners();
  }

  Future<bool> archive(int id) async {
    if (_disposed || _saving) return false;
    _saving = true;
    notifyListeners();
    try {
      await _repo.archive(id);
      await load();
      return true;
    } on CatalogFailure catch (e) {
      if (!_disposed) {
        _revision++;
        _error = e.message;
        _page = null;
      }
      return false;
    } finally {
      _saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    _timer?.cancel();
    super.dispose();
  }
}
