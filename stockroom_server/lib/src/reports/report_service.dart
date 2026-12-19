import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../session/authorization.dart';
import 'sales_csv.dart';

class ReportService {
  final Session session;
  ReportService(this.session);
  static const _maxExact = 9007199254740991;
  static const _filter =
      'FROM sale WHERE "workspaceId" = @workspace AND "soldAt" >= @start AND "soldAt" < @until';

  Never _invalid(String message) =>
      throw ReportError(code: 'validationFailed', message: message);

  DateTime _midnight(String date) {
    final parsed = date.length == 10
        ? DateTime.tryParse('${date}T00:00:00Z')
        : null;
    if (parsed == null ||
        parsed.year < 1970 ||
        parsed.toIso8601String().substring(0, 10) != date) {
      _invalid('Use valid YYYY-MM-DD dates from 1970 onwards.');
    }
    return parsed.subtract(indiaOffset);
  }

  Future<T> _read<T>(
    String first,
    String last,
    Future<T> Function(Transaction, Map<String, dynamic>) query,
  ) => session.db.transaction(
    (tx) async {
      final scope = await Authorization.resolve(
        session,
        managerOnly: true,
        transaction: tx,
      );
      final workspace = await Workspace.db.findById(
        session,
        scope.workspaceId,
        transaction: tx,
      );
      if (workspace?.timeZone != 'Asia/Kolkata') {
        _invalid('Reports require Asia/Kolkata.');
      }
      final start = _midnight(first);
      final until = _midnight(last).add(const Duration(days: 1));
      if (!until.isAfter(start) || until.difference(start).inDays > 90) {
        _invalid('Choose 1 to 90 days in date order.');
      }
      return query(tx, {
        'workspace': scope.workspaceId,
        'start': start,
        'until': until,
      });
    },
    settings: const TransactionSettings(
      isolationLevel: IsolationLevel.repeatableRead,
    ),
  );

  int _safe(Object? value) {
    if (value is int && value >= 0 && value <= _maxExact) return value;
    throw ReportError(
      code: 'overflow',
      message: 'Report value exceeds the supported range.',
    );
  }

  Future<List<SaleSummary>> _rows(
    Transaction tx,
    Map<String, dynamic> range,
    int offset,
    int limit,
  ) async {
    final result = await session.db.unsafeQuery(
      '''
 SELECT id,"soldAt","currencyCode","lineCount","totalMinor" $_filter
 ORDER BY "soldAt" DESC,id DESC LIMIT @take OFFSET @skip
 ''',
      parameters: QueryParameters.named({
        ...range,
        'take': limit,
        'skip': offset,
      }),
      transaction: tx,
    );
    return [
      for (final r in result)
        SaleSummary(
          id: _safe(r[0]),
          soldAt: (r[1] as DateTime).toUtc(),
          currencyCode: r[2] as String,
          lineCount: _safe(r[3]),
          totalMinor: _safe(r[4]),
        ),
    ];
  }

  Future<SalesReportPage> sales(
    String first,
    String last,
    int offset,
    int limit,
  ) => _read(first, last, (tx, range) async {
    if (offset < 0 || offset > _maxExact || limit < 1 || limit > 100) {
      _invalid('Use a valid offset and page size of 1 to 100.');
    }
    final totals = (await session.db.unsafeQuery(
      '''
 SELECT count(*),coalesce(sum("totalMinor"),0)::text $_filter
 ''',
      parameters: QueryParameters.named(range),
      transaction: tx,
    )).single;
    final count = _safe(totals[0]);
    final revenue = totals[1] as String;
    final average = count == 0
        ? BigInt.zero
        : (BigInt.parse(revenue) + BigInt.from(count ~/ 2)) ~/
              BigInt.from(count);
    return SalesReportPage(
      items: await _rows(tx, range, offset, limit),
      saleCount: count,
      revenueMinor: revenue,
      averageMinor: average.toString(),
    );
  });

  Future<String> exportSales(String first, String last, int maxRows) =>
      _read(first, last, (tx, range) async {
        if (maxRows < 1 || maxRows > 5000) {
          _invalid('Export limit must be 1 to 5000 sales.');
        }
        final rows = await _rows(tx, range, 0, maxRows + 1);
        if (rows.length > maxRows) {
          throw ReportError(
            code: 'exportTooLarge',
            message: 'More than $maxRows sales. Choose a narrower date range.',
          );
        }
        return salesCsv(rows);
      });
}
