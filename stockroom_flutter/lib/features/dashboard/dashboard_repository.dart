import 'package:stockroom_client/stockroom_client.dart';
export 'package:stockroom_client/stockroom_client.dart'
    show DashboardSummary, DailyRevenue, LowStockProduct, SaleSummary;

class DashboardFailure implements Exception {
  final String message;
  const DashboardFailure(this.message);
}

class DashboardRepository {
  final EndpointDashboard _endpoint;
  DashboardRepository(this._endpoint);

  Future<DashboardSummary> summary() async {
    try {
      return await _endpoint.summary();
    } on DashboardError catch (e) {
      throw DashboardFailure(e.message);
    } on AccessDenied {
      throw const DashboardFailure('Workspace access denied. Sign in again.');
    } on ServerpodClientUnauthorized {
      throw const DashboardFailure('Session expired. Sign in again.');
    } catch (_) {
      throw const DashboardFailure(
        'Could not load the overview. Check your connection and retry.',
      );
    }
  }
}
