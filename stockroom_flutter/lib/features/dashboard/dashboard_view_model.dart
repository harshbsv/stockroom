import 'package:flutter/foundation.dart';
import 'dashboard_repository.dart';

String formatPaise(BigInt paise) {
  final digits = paise.toString().padLeft(3, '0');
  final split = digits.length - 2;
  final result = StringBuffer('₹');
  for (var i = 0; i < split; i++) {
    final left = split - i;
    if (i > 0 && left >= 3 && left.isOdd) result.write(',');
    result.write(digits[i]);
  }
  return '${result.toString()}.${digits.substring(split)}';
}

typedef RevenuePoint = ({String date, BigInt paise});
typedef FinancialMetrics = ({
  BigInt revenue,
  BigInt inventory,
  List<RevenuePoint> trend,
});
typedef OverviewData = ({
  String date,
  int sales,
  int lowCount,
  List<SaleSummary> recent,
  List<LowStockProduct> low,
  FinancialMetrics? finances,
  DateTime refreshedAt,
});

class DashboardViewModel extends ChangeNotifier {
  final DashboardRepository _repository;
  final bool manager;
  DashboardViewModel(this._repository, {required this.manager});
  int _revision = 0;
  bool _disposed = false;
  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;
  OverviewData? _data;
  OverviewData? get data => _data;

  Future<void> refresh() async {
    if (_disposed) return;
    final revision = ++_revision;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _repository.summary();
      if (revision != _revision) return;
      // Require both the verified shell role and a financial response.
      final money = manager ? response.finances : null;
      _data = (
        date: response.businessDate,
        sales: response.todaySaleCount,
        lowCount: response.lowStockCount,
        recent: List<SaleSummary>.unmodifiable(response.recentSales),
        low: List<LowStockProduct>.unmodifiable(response.lowStockProducts),
        finances: money == null
            ? null
            : (
                revenue: BigInt.parse(money.todayRevenueMinor),
                inventory: BigInt.parse(money.inventoryValueMinor),
                trend: List<RevenuePoint>.unmodifiable(
                  money.revenueTrend.map(
                    (day) => (
                      date: day.businessDate,
                      paise: BigInt.parse(day.revenueMinor),
                    ),
                  ),
                ),
              ),
        refreshedAt: DateTime.now().toUtc(),
      );
    } on DashboardFailure catch (e) {
      if (revision != _revision) return;
      _error = e.message;
    } on FormatException {
      if (revision != _revision) return;
      _error = 'Could not read the financial summary. Please retry.';
    }
    if (_error != null) _data = null;
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    _data = null;
    super.dispose();
  }
}
