import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Dashboard', (sessions, endpoints) {
    final summary = endpoints.dashboard.summary;
    late Session db;
    late int workspace;
    late TestSessionBuilder manager, staff;
    late Membership actor;
    String key() => const Uuid().v4();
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

    ProductInput input(String sku) => ProductInput(
      name: 'Notebook',
      sku: sku,
      unitCostMinor: 125,
      sellingPriceMinor: 299,
      reorderThreshold: 2,
    );
    Future<int> product(String sku, [int units = 0]) async {
      final id = (await endpoints.product.create(manager, input(sku))).id;
      if (units > 0) {
        await endpoints.stock.receive(
          manager,
          ReceiptCommand(requestId: key(), productId: id, quantity: units),
        );
      }
      return id;
    }

    Future<SaleDetails> sell(int id, [int n = 1]) => endpoints.sale.create(
      staff,
      SaleCommand(
        requestId: key(),
        lines: [
          CartLineInput(
            productId: id,
            quantity: n,
            expectedUnitPriceMinor: 299,
          ),
        ],
      ),
    );

    test('empty workspace returns seven zero days and no previews', () async {
      final data = await summary(manager);
      expect(data.todaySaleCount, 0);
      expect(data.lowStockCount, 0);
      expect(data.recentSales, isEmpty);
      expect(data.lowStockProducts, isEmpty);
      final money = data.finances!;
      expect(money.inventoryValueMinor, '0');
      expect(money.todayRevenueMinor, '0');
      expect(money.revenueTrend, hasLength(7));
      expect(money.revenueTrend.last.businessDate, data.businessDate);
      expect(money.revenueTrend.map((d) => d.revenueMinor), everyElement('0'));
    });

    test(
      'active products include zero and threshold equality, exclude archived and above threshold',
      () async {
        final empty = await product('ZERO');
        final equal = await product('LOW', 2);
        await product('ABOVE', 3);
        await endpoints.product.archive(manager, await product('ARCHIVED'));
        final data = await summary(manager);
        expect(data.lowStockCount, 2);
        expect(data.lowStockProducts.map((p) => p.id), [empty, equal]);
        expect(data.finances!.inventoryValueMinor, '625');
      },
    );

    test(
      'committed sales retain historical revenue while inventory uses current cost',
      () async {
        final id = await product('BOOK', 5);
        await sell(id, 2);
        final last = await sell(id);
        await endpoints.product.update(
          manager,
          id,
          input('BOOK')
            ..unitCostMinor = 130
            ..sellingPriceMinor = 500,
        );
        final data = await summary(manager);
        expect(data.todaySaleCount, 2);
        expect(data.finances!.todayRevenueMinor, '897');
        expect(data.finances!.revenueTrend.last.revenueMinor, '897');
        expect(data.finances!.inventoryValueMinor, '260');
        expect(data.lowStockProducts.single.onHand, 2);
        expect(data.recentSales.first.id, last.id);
        expect(data.recentSales.first.totalMinor, 299);
      },
    );

    test(
      'staff wire response excludes manager-only fields and all costs',
      () async {
        final sale = await sell(await product('A', 2));
        final data = await summary(staff);
        expect(data.todaySaleCount, 1);
        expect(data.recentSales.single.id, sale.id);
        expect(data.lowStockProducts.single.sku, 'A');
        expect(data.finances, isNull);
        final json = jsonEncode(data.toJsonForProtocol());
        for (final field in [
          'finances',
          'inventoryValueMinor',
          'Revenue',
          'revenue',
          'unitCost',
          'Fingerprint',
          'MembershipId',
        ]) {
          expect(json, isNot(contains(field)));
        }
      },
    );

    test(
      'anonymous, unassigned and revoked members cannot read summaries',
      () async {
        await expectLater(
          summary(sessions),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
        final unassigned = await login(null, MembershipRole.staff);
        await expectLater(summary(unassigned), throwsA(isA<AccessDenied>()));
        await Membership.db.updateRow(db, actor..active = false);
        await expectLater(summary(manager), throwsA(isA<AccessDenied>()));
      },
    );

    test(
      'workspace isolation applies to all counts, money, trends and previews',
      () async {
        await sell(await product('LOCAL', 2));
        final other = (await Workspace.db.insertRow(
          db,
          Workspace(name: 'Birch'),
        )).id!;
        final foreign = await login(other, MembershipRole.manager);
        final data = await summary(foreign);
        expect(data.todaySaleCount, 0);
        expect(data.finances!.todayRevenueMinor, '0');
        expect(data.finances!.inventoryValueMinor, '0');
        expect(
          data.finances!.revenueTrend.map((d) => d.revenueMinor),
          everyElement('0'),
        );
        expect(data.lowStockCount, 0);
        expect(data.lowStockProducts, isEmpty);
        expect(data.recentSales, isEmpty);
      },
    );

    test('both previews stop at five without truncating totals', () async {
      final ids = [for (var i = 0; i < 7; i++) await product('SKU-$i', 1)];
      final sales = [for (final id in ids) await sell(id)];
      final data = await summary(manager);
      expect(data.todaySaleCount, 7);
      expect(data.finances!.todayRevenueMinor, '2093');
      expect(data.lowStockCount, 7);
      expect(data.lowStockProducts.map((p) => p.id), ids.take(5));
      expect(
        data.recentSales.map((s) => s.id),
        sales.reversed.take(5).map((s) => s.id),
      );
    });

    // Synthetic historical fixture. Insert a balanced 0 -> 1 -> 0 ledger
    // in one transaction, without editing any committed sale timestamps.
    Future<int> historical(DateTime time, int price) async {
      return db.db.transaction((tx) async {
        final received = time.subtract(const Duration(seconds: 1));
        final product = await Product.db.insertRow(
          db,
          Product(
            workspaceId: workspace,
            sku: key().toUpperCase(),
            name: 'Archive sample',
            sellingPriceMinor: price,
            unitCostMinor: 0,
            reorderThreshold: 0,
            createdAt: received,
            updatedAt: time,
          ),
          transaction: tx,
        );
        final sale = await Sale.db.insertRow(
          db,
          Sale(
            workspaceId: workspace,
            createdByMembershipId: actor.id!,
            requestId: UuidValue.fromString(key()),
            requestFingerprint: 'fixture',
            soldAt: time,
            totalMinor: price,
            currencyCode: 'INR',
            lineCount: 1,
          ),
          transaction: tx,
        );
        await SaleLine.db.insertRow(
          db,
          SaleLine(
            workspaceId: workspace,
            saleId: sale.id!,
            productId: product.id!,
            skuSnapshot: product.sku,
            productNameSnapshot: product.name,
            quantity: 1,
            unitPriceMinor: price,
            lineTotalMinor: price,
          ),
          transaction: tx,
        );
        await StockMovement.db.insert(db, [
          StockMovement(
            workspaceId: workspace,
            actorMembershipId: actor.id!,
            productId: product.id!,
            type: MovementType.receipt,
            quantityBefore: 0,
            quantityAfter: 1,
            quantityDelta: 1,
            manualRequestId: UuidValue.fromString(key()),
            requestFingerprint: 'fixture',
            createdAt: received,
          ),
          StockMovement(
            workspaceId: workspace,
            actorMembershipId: actor.id!,
            productId: product.id!,
            type: MovementType.sale,
            quantityBefore: 1,
            quantityAfter: 0,
            quantityDelta: -1,
            saleId: sale.id,
            createdAt: time,
          ),
        ], transaction: tx);
        return sale.id!;
      });
    }

    test(
      'Kolkata midnight is 18:30 UTC, both windows are half-open and ties use ID',
      () async {
        final now = DateTime.now().toUtc().add(const Duration(minutes: 330));
        final local = DateTime.utc(now.year, now.month, now.day);
        final today = DateTime.utc(now.year, now.month, now.day - 1, 18, 30);
        final week = today.subtract(const Duration(days: 6));
        final tomorrow = today.add(const Duration(days: 1));
        const tick = Duration(microseconds: 1);
        await historical(week.subtract(tick), 99);
        await historical(week, 101);
        await historical(today.subtract(tick), 203);
        final a = await historical(today, 401);
        final b = await historical(today, 502);
        await historical(tomorrow.subtract(tick), 603);
        await historical(tomorrow, 999);
        final result = await summary(manager);
        final trend = result.finances!.revenueTrend;
        expect(result.todaySaleCount, 3);
        expect((await summary(staff)).todaySaleCount, 3);
        expect(result.finances!.todayRevenueMinor, '1506');
        expect(trend.map((d) => d.revenueMinor), [
          '101',
          '0',
          '0',
          '0',
          '0',
          '203',
          '1506',
        ]);
        expect(trend.map((d) => d.businessDate), [
          for (var i = 6; i >= 0; i--)
            local
                .subtract(Duration(days: i))
                .toIso8601String()
                .substring(0, 10),
        ]);
        expect(result.recentSales.map((s) => s.id).skip(2).take(2), [b, a]);
      },
    );

    test(
      'unsafe numeric identifiers fail with a typed error before serialization',
      () async {
        await Product.db.insertRow(
          db,
          Product(
            id: 9007199254740992 + workspace,
            workspaceId: workspace,
            sku: 'TOO-LARGE',
            name: 'Boundary fixture',
            unitCostMinor: 0,
            sellingPriceMinor: 0,
            reorderThreshold: 0,
          ),
        );
        await expectLater(
          summary(manager),
          throwsA(
            isA<DashboardError>().having((e) => e.code, 'code', 'overflow'),
          ),
        );
      },
    );

    test(
      'odd inventory value beyond 2^53 survives protocol JSON exactly',
      () async {
        // All receipts go through the real service, including the final odd paise.
        for (var i = 0; i < 91; i++) {
          final item = await endpoints.product.create(
            manager,
            input('MAX-$i')..unitCostMinor = 100000000,
          );
          for (var j = 0; j < 10; j++) {
            await endpoints.stock.receive(
              manager,
              ReceiptCommand(
                productId: item.id,
                quantity: 100000,
                requestId: key(),
              ),
            );
          }
        }
        final odd = await product('ODD', 1);
        await endpoints.product.update(
          manager,
          odd,
          input('ODD')..unitCostMinor = 1,
        );
        final data = await summary(manager);
        final wire = jsonDecode(jsonEncode(data.toJsonForProtocol()));
        expect(wire['finances']['inventoryValueMinor'], '9100000000000001');
        final restored = DashboardSummary.fromJson(wire);
        expect(
          BigInt.parse(restored.finances!.inventoryValueMinor),
          BigInt.from(91) * BigInt.from(100000000000000) + BigInt.one,
        );
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}
