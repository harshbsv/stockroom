import 'package:stockroom/features/dashboard/dashboard_repository.dart';
import 'package:stockroom_client/stockroom_client.dart';

DashboardRepository fakeDashboard([FakeDashboard? api]) =>
    DashboardRepository(api ?? FakeDashboard());
DashboardSummary snapshot({int count = 1, String amount = '5990'}) =>
    DashboardSummary(
      businessDate: '2026-12-18',
      todaySaleCount: count,
      lowStockCount: 1,
      lowStockProducts: [
        LowStockProduct(
          id: 1,
          name: 'Canvas tote',
          sku: 'ACC-1',
          onHand: 1,
          reorderThreshold: 2,
        ),
      ],
      recentSales: [
        SaleSummary(
          id: 12,
          soldAt: DateTime.utc(2026, 12, 18),
          lineCount: 1,
          totalMinor: 19999,
          currencyCode: 'INR',
        ),
      ],
      finances: DashboardFinances(
        todayRevenueMinor: amount,
        inventoryValueMinor: '7500',
        revenueTrend: [
          for (var i = 12; i <= 18; i++)
            DailyRevenue(
              businessDate: '2026-12-$i',
              revenueMinor: i == 18 ? amount : '0',
            ),
        ],
      ),
    );

class FakeDashboard implements EndpointDashboard {
  int calls = 0;
  Future<DashboardSummary> Function()? fetch;
  @override
  Future<DashboardSummary> summary() async {
    calls++;
    return fetch == null ? snapshot() : await fetch!();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
