import 'dart:io';

import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:stockroom_server/src/generated/serverpod.dart';
import 'package:stockroom_server/src/stock/stock_service.dart';
import 'package:test/test.dart';

/// Two independent server lifetimes, sharing only a dedicated embedded test
/// database. Never attach to the development runner or its data directory.
void main() {
  test(
    'stock, ledger and request replay survive a Serverpod restart',
    () async {
      Future<void> boot(Future<void> Function(Session) action) async {
        final pod = Serverpod(
          ['-m', 'test', '--apply-migrations'],
          configOverride: (c) => c.copyWith(
            database: PostgresDatabaseConfig.embedded(
              name: 'stockroom_restart_test',
              maxConnectionCount: 10,
              dataPath: '.serverpod/restart/pgdata',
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
      await boot((session) async {
        for (final file in [
          '001_catalog_constraints',
          '002_stock_constraints',
        ]) {
          await session.db.unsafeSimpleExecute(
            await File('sql/$file.sql').readAsString(),
          );
        }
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
      });
    },
    tags: 'integration',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
