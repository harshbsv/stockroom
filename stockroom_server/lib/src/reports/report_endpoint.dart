import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'report_service.dart';

class ReportEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<SalesReportPage> sales(
    Session session,
    String localStartDate,
    String localEndDate, {
    int offset = 0,
    int limit = 25,
  }) =>
      ReportService(session).sales(localStartDate, localEndDate, offset, limit);

  Future<String> exportSales(
    Session session,
    String localStartDate,
    String localEndDate, {
    int maxRows = 5000,
  }) =>
      ReportService(session).exportSales(localStartDate, localEndDate, maxRows);
}
