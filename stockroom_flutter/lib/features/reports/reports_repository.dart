import 'package:stockroom_client/stockroom_client.dart';
export 'package:stockroom_client/stockroom_client.dart'
    show SalesReportPage, SaleSummary;

class ReportFailure implements Exception {
  final String message;
  final bool denied;
  const ReportFailure(this.message, {this.denied = false});
}

class ReportsRepository {
  final EndpointReport _api;
  ReportsRepository(this._api);
  static const pageSize = 10;

  Future<T> _request<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ReportError catch (e) {
      throw ReportFailure(e.message);
    } on AccessDenied {
      throw const ReportFailure(
        'Manager access required. Sign in again.',
        denied: true,
      );
    } on ServerpodClientUnauthorized {
      throw const ReportFailure(
        'Session expired. Sign in again.',
        denied: true,
      );
    } catch (_) {
      throw const ReportFailure(
        'Could not retrieve sales. Check your connection and retry.',
      );
    }
  }

  Future<SalesReportPage> sales(String start, String end, int offset) =>
      _request(() => _api.sales(start, end, offset: offset, limit: pageSize));
  Future<String> exportSales(String start, String end) =>
      _request(() => _api.exportSales(start, end, maxRows: 5000));
}
