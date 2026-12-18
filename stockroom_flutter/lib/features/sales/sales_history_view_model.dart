import 'package:flutter/foundation.dart';
import '../inventory/inventory_history_view_model.dart' show storeMidnightUtc;
import 'sales_repository.dart';

class SalesHistoryViewModel extends ChangeNotifier {
  final SalesRepository sales;
  SalesHistoryViewModel(this.sales);
  static const size = 10;
  int _revision = 0, _offset = 0;
  int get offset => _offset;
  DateTime? _start, _end;
  DateTime? get start => _start;
  DateTime? get end => _end;
  SalePage? _page;
  SalePage? get page => _page;
  String? _error;
  String? get error => _error;
  Future<void> dates(DateTime? start, DateTime? end) {
    _start = start;
    _end = end;
    return load(offset: 0);
  }

  Future<void> load({int? offset}) async {
    final token = ++_revision;
    _offset = offset ?? _offset;
    _page = null;
    _error = null;
    notifyListeners();
    try {
      final result = await sales.list(
        SaleQuery(
          offset: _offset,
          limit: size,
          from: _start == null ? null : storeMidnightUtc(_start!),
          until: _end == null
              ? null
              : storeMidnightUtc(_end!).add(const Duration(days: 1)),
        ),
      );
      if (token == _revision) _page = result;
    } on SalesFailure catch (e) {
      if (token == _revision) _error = e.message;
    }
    if (token == _revision) notifyListeners();
  }

  @override
  void dispose() {
    _revision++;
    super.dispose();
  }
}
