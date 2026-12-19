import 'package:stockroom_server/src/reports/sales_csv.dart';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'historical_sale.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Reports', (sessions, endpoints) {
    final api = endpoints.report;
    const date = '2026-12-19';
    late Session db;
    late int workspace;
    late TestSessionBuilder manager, staff;
    late Membership actor;
    Future<TestSessionBuilder> login(int? store, MembershipRole role) async {
      final user = await AuthUser.db.insertRow(db, AuthUser(scopeNames: {}));
      if (store != null) {
        final membership = await Membership.db.insertRow(
          db,
          Membership(workspaceId: store, role: role, authUserId: user.id!),
        );
        if (role == MembershipRole.manager && store == workspace) {
          actor = membership;
        }
      }
      return sessions.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          user.id.toString(),
          {},
        ),
      );
    }

    setUp(() async {
      db = sessions.build();
      for (final file in [
        '001_catalog_constraints',
        '002_stock_constraints',
        '003_sale_constraints',
      ]) {
        await db.db.unsafeSimpleExecute(
          await File('sql/$file.sql').readAsString(),
        );
      }
      workspace = (await Workspace.db.insertRow(
        db,
        Workspace(name: 'Cedar'),
      )).id!;
      manager = await login(workspace, MembershipRole.manager);
      staff = await login(workspace, MembershipRole.staff);
    });

    Future<SalesReportPage> page(
      TestSessionBuilder who, {
      String start = date,
      String end = date,
      int offset = 0,
      int limit = 1,
    }) => api.sales(who, start, end, offset: offset, limit: limit);
    Future<String> export(TestSessionBuilder who, {int cap = 5000}) =>
        api.exportSales(who, date, date, maxRows: cap);
    final midnight = DateTime.utc(2026, 12, 18, 18, 30);
    test(
      'half-open local days, tied pages, historical totals, rounding and bounded CSV',
      () async {
        await insertHistoricalSale(
          db,
          actor,
          midnight.subtract(const Duration(microseconds: 1)),
          999,
        );
        final a = await insertHistoricalSale(db, actor, midnight, 5);
        final b = await insertHistoricalSale(db, actor, midnight, 298);
        await insertHistoricalSale(
          db,
          actor,
          midnight.add(const Duration(days: 1)),
          999,
        );
        await db.db.unsafeSimpleExecute(
          'UPDATE product SET "sellingPriceMinor"=333 WHERE "workspaceId"=$workspace',
        );
        for (final offset in [0, 1, 2]) {
          final data = await page(manager, offset: offset);
          expect(data.saleCount, 2);
          expect(data.revenueMinor, '303');
          expect(data.averageMinor, '152');
          expect(data.items.map((e) => e.id), [b, a].skip(offset).take(1));
        }
        final csv = await export(manager, cap: 2);
        expect(csv.split('\r\n').skip(1), [
          for (final pair in [(b, '2.98'), (a, '0.05')])
            '${pair.$1},"2026-12-18T18:30:00.000Z","2026-12-19T00:00:00.000+05:30",1,${pair.$2},"INR"',
          '',
        ]);
        await expectLater(
          export(manager, cap: 1),
          throwsA(
            isA<ReportError>().having((e) => e.code, 'code', 'exportTooLarge'),
          ),
        );
        final other = await Workspace.db.insertRow(
          db,
          Workspace(name: 'Other'),
        );
        final foreign = await login(other.id, MembershipRole.manager);
        final empty = await page(foreign);
        expect(empty.items, isEmpty);
        expect(empty.saleCount, 0);
        expect(empty.averageMinor, '0');
        expect(empty.revenueMinor, '0');
        expect((await export(foreign)).trim().split('\n'), hasLength(1));
      },
    );
    test('paired dates, real days, page and export bounds', () async {
      await page(manager, start: '2026-01-01', end: '2026-03-31');
      for (final call in <Future<dynamic> Function()>[
        () => page(manager, start: '2026-01-01', end: '2026-04-01'),
        () => page(manager, start: '2026-02-30'),
        () => page(manager, start: ''),
        () => page(manager, end: '2026-12-18'),
        () => page(manager, limit: 101),
        () => page(manager, offset: -1),
        () => export(manager, cap: 5001),
        () => api.exportSales(manager, date, '', maxRows: 5),
      ]) {
        await expectLater(call(), throwsA(isA<ReportError>()));
      }
    });
    test('both methods reject anonymous, staff and revoked members', () async {
      await Membership.db.updateRow(db, actor..active = false);
      for (final who in [sessions, staff, manager]) {
        final denied = throwsA(
          who == sessions
              ? isA<ServerpodUnauthenticatedException>()
              : isA<AccessDenied>(),
        );
        await expectLater(page(who), denied);
        await expectLater(export(who), denied);
      }
    });
  }, rollbackDatabase: RollbackDatabase.disabled);
  test(
    'CSV preserves Unicode and quotes multiline text, neutralizes formulas',
    () {
      expect(csvText('a,"₹"\r\nb'), '"a,""₹""\r\nb"');
      for (final prefix in [
        '=',
        ' +',
        '-',
        '@',
        '\t',
        '\r',
        '\n',
        '\uFEFF=',
        '＋',
      ]) {
        expect(csvText('${prefix}1'), startsWith('"\''));
      }
    },
  );
}
