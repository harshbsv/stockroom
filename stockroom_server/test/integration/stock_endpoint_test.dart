import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Stock ledger', (sessions, endpoints) {
    final api = endpoints.stock;
    late TestSessionBuilder manager, staff, foreign;
    late int product, second, actor, store;
    String key() => const Uuid().v4();
    ProductInput input(String sku) => ProductInput(
      name: 'Pencil',
      sku: sku,
      unitCostMinor: 150,
      sellingPriceMinor: 250,
      reorderThreshold: 2,
    );
    ReceiptCommand receipt(int n, {String? request, int? id, String? reason}) =>
        ReceiptCommand(
          productId: id ?? product,
          requestId: request ?? key(),
          quantity: n,
          reason: reason,
        );
    AdjustmentCommand adjustment(
      int n, {
      String? request,
      String reason = 'Count correction',
    }) => AdjustmentCommand(
      productId: product,
      requestId: request ?? key(),
      delta: n,
      reason: reason,
    );
    Matcher failure(String code) =>
        throwsA(isA<StockError>().having((e) => e.code, 'code', code));

    setUp(() async {
      final db = sessions.build();
      for (final file in ['001_catalog_constraints', '002_stock_constraints']) {
        await db.db.unsafeSimpleExecute(
          await File('sql/$file.sql').readAsString(),
        );
      }
      store = (await Workspace.db.insertRow(db, Workspace(name: 'Local'))).id!;
      final other = (await Workspace.db.insertRow(
        db,
        Workspace(name: 'Foreign'),
      )).id!;
      Future<TestSessionBuilder> member(
        int workspace,
        MembershipRole role,
      ) async {
        final user = await AuthUser.db.insertRow(db, AuthUser(scopeNames: {}));
        final row = await Membership.db.insertRow(
          db,
          Membership(workspaceId: workspace, authUserId: user.id!, role: role),
        );
        if (workspace == store && role == MembershipRole.manager) {
          actor = row.id!;
        }
        return sessions.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user.id.toString(),
            {},
          ),
        );
      }

      manager = await member(store, MembershipRole.manager);
      staff = await member(store, MembershipRole.staff);
      foreign = await member(other, MembershipRole.manager);
      product = (await endpoints.product.create(manager, input('PEN'))).id;
      second = (await endpoints.product.create(manager, input('INK'))).id;
    });

    Future<List<StockMovement>> check(int balance, int count, {int? id}) async {
      final db = sessions.build();
      final target = id ?? product;
      final row = await Product.db.findById(db, target);
      expect(row!.onHand, balance);
      final movements = await StockMovement.db.find(
        db,
        where: (m) => m.productId.equals(target),
        orderBy: (m) => m.id,
      );
      expect(movements, hasLength(count));
      var running = 0;
      for (final m in movements) {
        expect(m.workspaceId, store);
        expect(m.actorMembershipId, actor);
        expect(m.quantityBefore, running);
        running += m.quantityDelta;
        expect(m.quantityAfter, running);
        expect(m.createdAt.isUtc, isTrue);
        expect(m.manualRequestId, isNotNull);
        expect(m.saleId, isNull);
      }
      expect(running, balance);
      return movements;
    }

    // Hold the target row(s) until PostgreSQL reports both independent
    // sessions waiting. This proves overlap even on a slow worker.
    Future<List<Object>> race(
      Future<Object> Function() a,
      Future<Object> Function() b, {
      bool gateInserts = false,
    }) async {
      final gate = sessions.build();
      late Future<List<Object>> results;
      await gate.db.transaction((tx) async {
        if (gateInserts) {
          await gate.db.unsafeSimpleQuery(
            'SELECT pg_advisory_xact_lock(82461)',
            transaction: tx,
          );
        } else {
          await Product.db.findById(
            gate,
            product,
            transaction: tx,
            lockMode: LockMode.forUpdate,
          );
        }
        final start = Completer<void>();
        Future<Object> run(Future<Object> Function() operation) async {
          await start.future;
          try {
            return await operation();
          } on StockError catch (e) {
            return e;
          } on ProductError catch (e) {
            return e;
          }
        }

        results = Future.wait([run(a), run(b)]);
        start.complete();
        for (var i = 0; i < 300; i++) {
          final waits = await sessions.build().db.unsafeSimpleQuery(
            "SELECT count(*) FROM pg_stat_activity WHERE datname=current_database() AND wait_event_type='Lock'",
          );
          if (int.parse(waits.single.first.toString()) >= 2) return;
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        fail('Expected two independent blocked database sessions.');
      });
      return results;
    }

    test(
      'signed adjustments, actor, balances and product CRUD cannot bypass stock',
      () async {
        await api.receive(manager, receipt(5));
        await api.adjust(manager, adjustment(3));
        await api.adjust(manager, adjustment(-6));
        final forged = ProductInput.fromJson({
          ...input('PEN').toJson(),
          'onHand': 888,
        });
        await endpoints.product.update(manager, product, forged);
        await expectLater(
          endpoints.product.archive(manager, product),
          throwsA(isA<ProductError>()),
        );
        expect((await endpoints.product.get(staff, product)).onHand, 2);
        final rows = await check(2, 3);
        expect(rows.map((m) => m.quantityDelta), [5, 3, -6]);
        expect(rows.last.reason, 'Count correction');
      },
    );

    test(
      'request namespace belongs to the workspace and includes the actor',
      () async {
        final request = key();
        await api.receive(manager, receipt(2, request: request));
        final db = sessions.build();
        final user = await AuthUser.db.insertRow(db, AuthUser(scopeNames: {}));
        await Membership.db.insertRow(
          db,
          Membership(
            workspaceId: store,
            authUserId: user.id!,
            role: MembershipRole.manager,
          ),
        );
        final colleague = sessions.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user.id.toString(),
            {},
          ),
        );
        await expectLater(
          api.receive(colleague, receipt(2, request: request)),
          failure('idempotencyConflict'),
        );
        final remote = await endpoints.product.create(foreign, input('PEN'));
        final result = await api.receive(
          foreign,
          receipt(3, id: remote.id, request: request),
        );
        expect(result.quantityAfter, 3);
        expect(
          (await api.history(manager, MovementQuery())).items.single.productId,
          product,
        );
        await check(2, 1);
      },
    );

    test(
      'PostgreSQL enforces balance, source, workspace and append-only rules',
      () async {
        final db = sessions.build();
        final remote = await endpoints.product.create(
          foreign,
          input('FOREIGN'),
        );
        StockMovement candidate() => StockMovement(
          workspaceId: store,
          productId: product,
          actorMembershipId: actor,
          type: MovementType.receipt,
          quantityDelta: 1,
          quantityBefore: 0,
          quantityAfter: 1,
          manualRequestId: const Uuid().v4obj(),
          requestFingerprint: 'fixture',
        );
        for (final (invalid, constraint) in [
          (candidate()..quantityAfter = 0, 'movement_balance'),
          (candidate()..type = MovementType.adjustment, 'movement_source'),
          (candidate()..type = MovementType.sale, 'movement_source'),
          (candidate()..productId = remote.id, 'movement_product_scope'),
        ]) {
          await expectLater(
            StockMovement.db.insertRow(db, invalid),
            throwsA(
              isA<DatabaseQueryException>().having(
                (e) => e.constraintName,
                'constraint',
                constraint,
              ),
            ),
          );
        }
        // Statement triggers also fire on an empty selection. No ledger rows are touched.
        await expectLater(
          db.db.unsafeSimpleExecute(
            'UPDATE stock_movement SET reason = reason WHERE false',
          ),
          throwsA(
            isA<DatabaseQueryException>().having(
              (e) => e.code,
              'code',
              '23514',
            ),
          ),
        );
        await check(0, 0);
      },
    );

    test('invalid commands and insufficient stock never commit', () async {
      for (final n in [0, -1, 100001]) {
        await expectLater(
          api.receive(manager, receipt(n)),
          failure('validation'),
        );
      }
      for (final n in [0, -100001, 100001, -9223372036854775808]) {
        await expectLater(
          api.adjust(manager, adjustment(n)),
          failure('validation'),
        );
      }
      await expectLater(
        api.adjust(manager, adjustment(1, reason: '  ')),
        failure('validation'),
      );
      await expectLater(
        api.receive(manager, receipt(1, reason: 'x' * 501)),
        failure('validation'),
      );
      await expectLater(
        api.receive(manager, receipt(1, request: 'invalid')),
        failure('validation'),
      );
      await expectLater(
        api.adjust(manager, adjustment(-1)),
        failure('insufficientStock'),
      );
      await check(0, 0);
    });

    test(
      'absolute stock ceiling applies to receipts and adjustments',
      () async {
        for (var i = 0; i < 10; i++) {
          await api.receive(manager, receipt(100000));
        }
        await expectLater(
          api.receive(manager, receipt(1)),
          failure('validation'),
        );
        await expectLater(
          api.adjust(manager, adjustment(1)),
          failure('validation'),
        );
        await check(1000000, 10);
      },
    );

    test('rejects anonymous, staff, foreign and archived changes', () async {
      await expectLater(
        api.receive(sessions, receipt(1)),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      final denied = throwsA(isA<AccessDenied>());
      await expectLater(api.receive(staff, receipt(1)), denied);
      await expectLater(api.adjust(staff, adjustment(1)), denied);
      await expectLater(api.history(staff, MovementQuery()), denied);
      await expectLater(api.receive(foreign, receipt(1)), failure('notFound'));
      await expectLater(
        api.adjust(foreign, adjustment(1)),
        failure('notFound'),
      );
      await endpoints.product.archive(manager, product);
      await expectLater(
        api.receive(manager, receipt(1)),
        failure('inactiveProduct'),
      );
      await expectLater(
        api.adjust(manager, adjustment(1)),
        failure('inactiveProduct'),
      );
      await check(0, 0);
    });

    test(
      'replay returns immutable original result even after archive',
      () async {
        final id = key();
        final first = await api.receive(
          manager,
          receipt(4, request: id, reason: ' Delivery '),
        );
        final remove = adjustment(-4);
        final last = await api.adjust(manager, remove);
        expect((await api.adjust(manager, remove)).id, last.id);
        await endpoints.product.archive(manager, product);
        final retry = await api.receive(
          manager,
          receipt(4, request: id.toUpperCase(), reason: 'Delivery'),
        );
        expect(retry.id, first.id);
        expect(retry.quantityAfter, 4);
        for (final changed in [
          receipt(3, request: id, reason: 'Delivery'),
          receipt(4, request: id),
          receipt(4, id: second, request: id, reason: 'Delivery'),
        ]) {
          await expectLater(
            api.receive(manager, changed),
            failure('idempotencyConflict'),
          );
        }
        await expectLater(
          api.adjust(manager, adjustment(4, request: id, reason: 'Delivery')),
          failure('idempotencyConflict'),
        );
        await check(0, 2);
        await check(0, 0, id: second);
      },
    );

    test(
      'concurrent duplicate decrements return one committed result',
      () async {
        await api.receive(manager, receipt(1));
        final command = adjustment(-1);
        final results = await race(
          () => api.adjust(manager, command),
          () => api.adjust(manager, command),
        );
        expect(
          results.cast<MovementResult>().map((m) => m.id).toSet(),
          hasLength(1),
        );
        await check(0, 2);
      },
    );

    test('two decrements competing for last unit cannot overspend', () async {
      await api.receive(manager, receipt(1));
      final results = await race(
        () => api.adjust(manager, adjustment(-1)),
        () => api.adjust(manager, adjustment(-1)),
      );
      expect(results.whereType<StockError>().single.code, 'insufficientStock');
      expect(results.whereType<MovementResult>().single.quantityAfter, 0);
      await check(0, 2);
    });

    test('catalog edit and receipt preserve both changes', () async {
      final results = await race(
        () => endpoints.product.update(
          manager,
          product,
          input('NEW')..sellingPriceMinor = 700,
        ),
        () => api.receive(manager, receipt(7)),
      );
      expect(results.whereType<MovementResult>(), hasLength(1));
      expect(
        (await Product.db.findById(
          sessions.build(),
          product,
        ))!.sellingPriceMinor,
        700,
      );
      await check(7, 1);
    });

    test('archive and receipt serialize on the same row', () async {
      final results = await race(
        () => endpoints.product.archive(manager, product),
        () => api.receive(manager, receipt(2)),
      );
      final row = (await Product.db.findById(sessions.build(), product))!;
      if (row.isActive) {
        expect(results.whereType<ProductError>().single.code, 'validation');
        await check(2, 1);
      } else {
        expect(results.whereType<StockError>().single.code, 'inactiveProduct');
        await check(0, 0);
      }
    });

    test('history scopes, pages and uses half-open UTC intervals', () async {
      final a = await api.receive(manager, receipt(1));
      final b = await api.receive(manager, receipt(2, id: second));
      final c = await api.adjust(manager, adjustment(1));
      final first = await api.history(manager, MovementQuery(limit: 2));
      expect(first.items.map((m) => m.id), [c.id, b.id]);
      expect(first.hasMore, isTrue);
      final last = await api.history(
        manager,
        MovementQuery(offset: 2, limit: 2),
      );
      expect(last.items.single.id, a.id);
      expect(last.hasMore, isFalse);
      expect(
        (await api.history(
          manager,
          MovementQuery(productId: product),
        )).items.map((m) => m.id),
        [c.id, a.id],
      );
      expect(
        (await api.history(
          manager,
          MovementQuery(from: b.createdAt, until: c.createdAt),
        )).items.single.id,
        b.id,
      );
      expect(
        (await api.history(foreign, MovementQuery(productId: product))).items,
        isEmpty,
      );
      for (final q in [
        MovementQuery(limit: 101),
        MovementQuery(limit: 0),
        MovementQuery(offset: -1),
        MovementQuery(from: c.createdAt, until: a.createdAt),
        MovementQuery(
          from: a.createdAt,
          until: a.createdAt.add(const Duration(days: 91)),
        ),
      ]) {
        await expectLater(api.history(manager, q), failure('validation'));
      }
      await check(2, 2);
    });

    test(
      'database insert failure rolls back the preceding product update',
      () async {
        await sessions.build().db.unsafeSimpleExecute(
          "ALTER TABLE stock_movement ADD CONSTRAINT test_fail_insert CHECK (reason IS DISTINCT FROM 'reject-insert')",
        );
        final old = (await Product.db.findById(sessions.build(), product))!;
        await expectLater(
          api.receive(manager, receipt(3, reason: 'reject-insert')),
          throwsA(
            isA<DatabaseQueryException>().having(
              (e) => e.constraintName,
              'constraint',
              'test_fail_insert',
            ),
          ),
        );
        expect(
          (await Product.db.findById(sessions.build(), product))!.updatedAt,
          old.updatedAt,
        );
        await check(0, 0);
      },
    );

    test(
      'same key on different products reconciles after unique violation',
      () async {
        // Block both inserts after their balance updates to force the unique race.
        await sessions.build().db.unsafeSimpleExecute(r'''
        CREATE FUNCTION gate_manual_insert() RETURNS trigger LANGUAGE plpgsql AS $$
        BEGIN
          PERFORM pg_advisory_xact_lock_shared(82461);
          RETURN NEW;
        END $$;
        CREATE TRIGGER gate_manual_insert BEFORE INSERT ON stock_movement
          FOR EACH ROW EXECUTE FUNCTION gate_manual_insert();
      ''');
        final id = key();
        final results = await race(
          () => api.receive(manager, receipt(5, request: id)),
          () => api.receive(manager, receipt(5, id: second, request: id)),
          gateInserts: true,
        );
        expect(
          results.whereType<StockError>().single.code,
          'idempotencyConflict',
        );
        final winner = results.whereType<MovementResult>().single;
        await check(5, 1, id: winner.productId);
        await check(0, 0, id: winner.productId == product ? second : product);
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}
