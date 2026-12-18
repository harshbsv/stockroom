import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../session/authorization.dart';

class DashboardService {
  final Session session;
  DashboardService(this.session);

  static const _limit = 5;
  static const _week = 7;
  // The workspace constraint fixes the demo to modern Asia/Kolkata.
  static const _offset = Duration(hours: 5, minutes: 30);

  static String _date(DateTime local) =>
      local.toIso8601String().substring(0, 10);

  static int _safe(int value) {
    if (value < 0 || value > 9007199254740991) {
      throw DashboardError(
        code: 'overflow',
        message: 'A dashboard value exceeds the supported range.',
      );
    }
    return value;
  }

  Future<DashboardSummary> summary() => session.db.transaction(
    (tx) async {
      final scope = await Authorization.resolve(session, transaction: tx);
      final manager = scope.role == MembershipRole.manager;
      final workspace = scope.workspaceId;
      final local = DateTime.now().toUtc().add(_offset);
      final midnight = DateTime.utc(local.year, local.month, local.day);
      final today = midnight.subtract(_offset);
      final start = manager
          ? today.subtract(const Duration(days: _week - 1))
          : today;
      final until = today.add(const Duration(days: 1));

      // Group by whole elapsed days from the first local midnight. The
      // half-open predicate leaves the indexed UTC column unmodified.
      final days = await session.db.unsafeQuery(
        '''
      SELECT extract(day FROM "soldAt" - CAST(@start AS timestamp))::int,
             count(*) ${manager ? ', sum("totalMinor")::text' : ''}
      FROM sale
      WHERE "workspaceId" = @workspace AND "soldAt" >= @start AND "soldAt" < @until
      GROUP BY 1
    ''',
        parameters: QueryParameters.named({
          'workspace': workspace,
          'start': start,
          'until': until,
        }),
        transaction: tx,
      );
      final buckets = {for (final row in days) row[0] as int: row};
      final current = buckets[manager ? _week - 1 : 0];

      // Select only the authorized columns. Widen before multiplying.
      final stock = (await session.db.unsafeQuery(
        '''
      SELECT count(*) FILTER (WHERE "onHand" <= "reorderThreshold")
      ${manager ? ', coalesce(sum("unitCostMinor"::numeric * "onHand"), 0)::text' : ''}
      FROM product WHERE "workspaceId" = @workspace AND "isActive"
    ''',
        parameters: QueryParameters.named({'workspace': workspace}),
        transaction: tx,
      )).single;
      final low = await session.db.unsafeQuery(
        '''
      SELECT id, name, sku, "onHand", "reorderThreshold" FROM product
      WHERE "workspaceId" = @workspace AND "isActive" AND "onHand" <= "reorderThreshold"
      ORDER BY name, id LIMIT @limit
    ''',
        parameters: QueryParameters.named({
          'workspace': workspace,
          'limit': _limit,
        }),
        transaction: tx,
      );
      final recent = await Sale.db.find(
        session,
        where: (s) => s.workspaceId.equals(workspace),
        orderByList: (s) => [s.soldAt.desc(), s.id.desc()],
        limit: _limit,
        transaction: tx,
      );

      return DashboardSummary(
        businessDate: _date(midnight),
        todaySaleCount: current == null ? 0 : _safe(current[1] as int),
        lowStockCount: _safe(stock[0] as int),
        lowStockProducts: [
          for (final row in low)
            LowStockProduct(
              id: _safe(row[0] as int),
              name: row[1] as String,
              sku: row[2] as String,
              onHand: _safe(row[3] as int),
              reorderThreshold: _safe(row[4] as int),
            ),
        ],
        recentSales: [
          for (final sale in recent)
            SaleSummary(
              id: _safe(sale.id!),
              soldAt: sale.soldAt.toUtc(),
              currencyCode: sale.currencyCode,
              totalMinor: _safe(sale.totalMinor),
              lineCount: _safe(sale.lineCount),
            ),
        ],
        finances: manager
            ? DashboardFinances(
                todayRevenueMinor: current?[2] as String? ?? '0',
                inventoryValueMinor: stock[1] as String,
                revenueTrend: [
                  for (var i = 0; i < _week; i++)
                    DailyRevenue(
                      businessDate: _date(
                        midnight.subtract(Duration(days: _week - 1 - i)),
                      ),
                      revenueMinor: buckets[i]?[2] as String? ?? '0',
                    ),
                ],
              )
            : null,
      );
    },
    settings: const TransactionSettings(
      isolationLevel: IsolationLevel.repeatableRead,
    ),
  );
}
