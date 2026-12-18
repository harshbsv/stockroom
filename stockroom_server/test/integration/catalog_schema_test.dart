import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

Matcher violates(String name) => throwsA(
  isA<DatabaseQueryException>().having(
    (e) => e.constraintName,
    'constraint',
    name,
  ),
);

void main() {
  withServerpod('Catalog schema', (sessions, _) {
    late Session session;
    late int workspace;
    late int other;

    setUp(() async {
      session = sessions.build();
      await session.db.unsafeSimpleExecute(
        await File('sql/001_catalog_constraints.sql').readAsString(),
      );
      workspace = (await Workspace.db.insertRow(
        session,
        Workspace(name: 'North'),
      )).id!;
      other = (await Workspace.db.insertRow(
        session,
        Workspace(name: 'South'),
      )).id!;
    });

    Product sample(int id) => Product(
      workspaceId: id,
      sku: 'A-1.X_2',
      name: 'Notebook',
      unitCostMinor: 1000,
      sellingPriceMinor: 1500,
      reorderThreshold: 3,
    );

    test(
      'committed rows survive a change of session and retain defaults',
      () async {
        final row = await Product.db.insertRow(session, sample(workspace));
        final reader = sessions.build();
        final stored = (await Product.db.findById(reader, row.id!))!;
        expect(stored.workspaceId, workspace);
        expect(stored.unitCostMinor, 1000);
        expect(stored.onHand, 0);
        expect(stored.isActive, isTrue);
        final store = (await Workspace.db.findById(reader, workspace))!;
        expect(store.currencyCode, 'INR');
        expect(store.timeZone, 'Asia/Kolkata');
        expect(store.createdAt.isUtc, isTrue);
      },
    );

    test('archived SKUs remain reserved within their workspace', () async {
      await Product.db.insertRow(session, sample(workspace)..isActive = false);
      await Product.db.insertRow(session, sample(other));
      await expectLater(
        Product.db.insertRow(session, sample(workspace)),
        violates('product_workspace_sku'),
      );
    });

    test(
      'one active membership per auth user, one row per workspace',
      () async {
        final user = await AuthUser.db.insertRow(
          session,
          AuthUser(scopeNames: {}),
        );
        Future<Membership> add(int id, bool active) => Membership.db.insertRow(
          session,
          Membership(
            workspaceId: id,
            authUserId: user.id!,
            active: active,
            role: active ? MembershipRole.manager : MembershipRole.staff,
          ),
        );
        final first = await add(workspace, true);
        expect(
          (await Membership.db.findById(sessions.build(), first.id!))!.role,
          MembershipRole.manager,
        );
        await expectLater(add(other, true), violates('membership_one_active'));
        await add(other, false);
        await expectLater(
          add(workspace, false),
          violates('membership_workspace_user'),
        );
      },
    );

    test('foreign keys reject missing parents', () async {
      await expectLater(
        Product.db.insertRow(session, sample(-1)),
        violates('product_fk_0'),
      );
      await expectLater(
        Membership.db.insertRow(
          session,
          Membership(
            workspaceId: workspace,
            authUserId: const Uuid().v4obj(),
            role: MembershipRole.staff,
          ),
        ),
        violates('membership_fk_1'),
      );
    });

    test('invalid persisted values are rejected', () async {
      await expectLater(
        Workspace.db.insertRow(session, Workspace(name: '  ')),
        violates('workspace_details'),
      );
      for (final invalid in [
        sample(workspace)..sku = 'lower',
        sample(workspace)..sku = 'X' * 41,
        sample(workspace)..name = '',
        sample(workspace)..description = 'x' * 501,
        sample(workspace)..unitCostMinor = -1,
        sample(workspace)..sellingPriceMinor = 100000001,
        sample(workspace)..onHand = -1,
        sample(workspace)..onHand = 1000001,
        sample(workspace)..reorderThreshold = -1,
      ]) {
        await expectLater(
          Product.db.insertRow(session, invalid),
          violates('product_details'),
        );
      }
    });
  }, rollbackDatabase: RollbackDatabase.disabled);
}
