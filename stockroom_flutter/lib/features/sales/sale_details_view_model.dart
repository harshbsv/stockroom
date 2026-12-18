import 'package:flutter/foundation.dart';
import 'sales_repository.dart';

class SaleDetailsViewModel extends ChangeNotifier {
  final SalesRepository sales;
  final int id;
  SaleDetailsViewModel(this.sales, this.id);
  SaleDetails? _details;
  SaleDetails? get details => _details;
  String? _error;
  String? get error => _error;
  int _revision = 0;
  Future<void> load() async {
    final token = ++_revision;
    _error = null;
    _details = null;
    notifyListeners();
    try {
      final result = await sales.get(id);
      if (token == _revision) _details = result;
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
