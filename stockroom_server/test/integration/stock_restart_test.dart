import 'dart:io';

import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:stockroom_server/src/generated/serverpod.dart';
import 'package:stockroom_server/src/stock/stock_service.dart';
import 'package:stockroom_server/src/sales/sale_service.dart';
import 'package:test/test.dart';

/// Three independent server lifetimes, sharing only a dedicated embedded test
/// database. Never attach to the development runner or its data directory.
void main() {
  test(
    'stock, sales and request replay survive a Serverpod restart',
    () async {
      final fresh = Platform.environment['STOCKROOM_FRESH_TEST'] == '1';
      final path = fresh
          ? '.serverpod/fresh-${DateTime.now().microsecondsSinceEpoch}/pgdata'
          : '.serverpod/restart/pgdata';
      if (fresh && Directory(path).existsSync()) {
        fail(
          'Fresh test requires an unused data directory. Existing data left intact.',
        );
      }
      Future<void> boot(Future<void> Function(Session) action) async {
        final pod = Serverpod(
          ['-m', 'test', '--apply-migrations'],
          configOverride: (c) => c.copyWith(
            database: PostgresDatabaseConfig.embedded(
              name: 'stockroom_restart_test',
              maxConnectionCount: 10,
              dataPath: path,
            ),
          ),
        );
        try {
          await pod.start(runInGuardedZone: false);
          await pod.withSession(action, enableLogging: false);
        } finally {
          await pod.shutdown(exitProcess: false);
        }
      }

      late AuthenticationInfo identity;
      late ReceiptCommand command;
      late int movementId;
      late SaleCommand sale;
      late int saleId;
      await boot((session) async {
        for (final file in [
          '001_catalog_constraints',
          '002_stock_constraints',
          '003_sale_constraints',
        ]) {
          await session.db.unsafeSimpleExecute(
            await File('sql/$file.sql').readAsString(),
          );
        }
        final checks = await session.db.unsafeSimpleQuery(r'''
        SELECT count(*) FROM pg_constraint WHERE convalidated AND conname IN
          ('movement_product_scope','movement_actor_scope','movement_sale_scope',
           'sale_actor_scope','line_sale_scope','line_product_scope','movement_sale_line')
        UNION ALL SELECT count(*) FROM pg_indexes WHERE indexname='membership_one_active'
          AND indexdef LIKE '%WHERE active'
        UNION ALL SELECT count(*) FROM pg_trigger WHERE tgenabled='O' AND tgname IN
          ('sale_immutable','sale_line_immutable','stock_movement_immutable','sale_complete','sale_line_complete')
        ''');
        expect(checks.map((row) => row.first.toString()), ['7', '1', '5']);
        final user = await AuthUser.db.insertRow(
          session,
          AuthUser(scopeNames: {}),
        );
        final workspace = await Workspace.db.insertRow(
          session,
          Workspace(name: 'Restart fixture'),
        );
        await Membership.db.insertRow(
          session,
          Membership(
            workspaceId: workspace.id!,
            authUserId: user.id!,
            role: MembershipRole.manager,
          ),
        );
        final product = await Product.db.insertRow(
          session,
          Product(
            workspaceId: workspace.id!,
            name: 'Book',
            sku: 'BOOK',
            sellingPriceMinor: 2500,
            unitCostMinor: 1000,
            reorderThreshold: 1,
          ),
        );
        identity = AuthenticationInfo(user.id.toString(), {}, authId: 'test');
        session.updateAuthenticated(identity);
        command = ReceiptCommand(
          productId: product.id!,
          requestId: const Uuid().v4(),
          quantity: 5,
        );
        movementId = (await StockService(session).receive(command)).id;
      });

      await boot((session) async {
        session.updateAuthenticated(identity);
        expect(
          (await Product.db.findById(session, command.productId))!.onHand,
          5,
        );
        expect(
          (await StockMovement.db.findById(session, movementId))!.quantityAfter,
          5,
        );
        expect((await StockService(session).receive(command)).id, movementId);
        expect(
          await StockMovement.db.count(
            session,
            where: (m) => m.productId.equals(command.productId),
          ),
          1,
        );
        expect(
          (await Product.db.findById(session, command.productId))!.onHand,
          5,
        );
        sale = SaleCommand(
          requestId: const Uuid().v4(),
          lines: [
            CartLineInput(
              productId: command.productId,
              quantity: 2,
              expectedUnitPriceMinor: 2500,
            ),
          ],
        );
        saleId = (await SaleService(session).create(sale)).id;
      });
      await boot((session) async {
        session.updateAuthenticated(identity);
        final service = SaleService(session);
        expect((await service.get(saleId)).totalMinor, 5000);
        expect((await service.create(sale)).id, saleId);
        expect(
          (await Product.db.findById(session, command.productId))!.onHand,
          3,
        );
        expect(
          await StockMovement.db.count(
            session,
            where: (m) => m.saleId.equals(saleId),
          ),
          1,
        );
      });
    },
    tags: 'integration',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
