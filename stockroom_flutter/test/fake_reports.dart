import 'package:stockroom/features/reports/reports_repository.dart';
import 'package:stockroom_client/stockroom_client.dart';

ReportsRepository fakeReports([FakeReport? api]) =>
    ReportsRepository(api ?? FakeReport());

class FakeReport implements EndpointReport {
  Future<SalesReportPage> Function(int)? fetch;
  Future<String> Function()? csv;
  String? first, last;
  int exports = 0;
  @override
  Future<SalesReportPage> sales(
    String start,
    String end, {
    required int offset,
    required int limit,
  }) async {
    first = start;
    last = end;
    return fetch == null ? sample(offset) : await fetch!(offset);
  }

  SalesReportPage sample(int offset) => SalesReportPage(
    items: [
      for (var i = offset; i < offset + 10 && i < 11; i++)
        SaleSummary(
          id: i + 1,
          soldAt: DateTime.utc(2026, 12, 19),
          currencyCode: 'INR',
          lineCount: 1,
          totalMinor: 101,
        ),
    ],
    saleCount: 11,
    revenueMinor: '1111',
    averageMinor: '101',
  );
  @override
  Future<String> exportSales(
    String start,
    String end, {
    required int maxRows,
  }) async {
    exports++;
    return csv == null ? 'receipt_id' : await csv!();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
