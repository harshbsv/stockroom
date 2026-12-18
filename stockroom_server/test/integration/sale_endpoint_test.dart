import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'transaction_race.dart';

void main() {
  withServerpod('Sales', (sessions, endpoints) {
    final api = endpoints.sale;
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
    Matcher failure(String code) =>
        throwsA(isA<SaleError>().having((e) => e.code, 'code', code));

    setUp(() async {
      final db = sessions.build();
      for (final file in [
        '001_catalog_constraints',
        '002_stock_constraints',
        '003_sale_constraints',
      ]) {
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

    CartLineInput line(int id, [int quantity = 1, int price = 250]) =>
        CartLineInput(
          productId: id,
          quantity: quantity,
          expectedUnitPriceMinor: price,
        );
    SaleCommand cart(List<CartLineInput> lines, [String? request]) =>
        SaleCommand(requestId: request ?? key(), lines: lines);
    Future<MovementResult> receive(int n, [int? id]) => endpoints.stock.receive(
      manager,
      ReceiptCommand(productId: id ?? product, requestId: key(), quantity: n),
    );
    Future<SaleDetails> sell([int n = 1]) =>
        api.create(manager, cart([line(product, n)]));

    Future<void> check(int a, int b, int sales, int lines) async {
      final db = sessions.build();
      expect(
        await Sale.db.count(db, where: (s) => s.workspaceId.equals(store)),
        sales,
      );
      expect(
        await SaleLine.db.count(db, where: (l) => l.workspaceId.equals(store)),
        lines,
      );
      final movements = await StockMovement.db.find(
        db,
        where: (m) => m.workspaceId.equals(store),
        orderBy: (m) => m.id,
      );
      expect(
        movements.where((m) => m.type == MovementType.sale),
        hasLength(lines),
      );
      for (final entry in {product: a, second: b}.entries) {
        var balance = 0;
        for (final m in movements.where((m) => m.productId == entry.key)) {
          expect(m.quantityBefore, balance);
          balance += m.quantityDelta;
          expect(m.quantityAfter, balance);
          if (m.type == MovementType.sale) {
            final sale = await Sale.db.findById(db, m.saleId!);
            expect(sale!.createdByMembershipId, m.actorMembershipId);
            final row = await SaleLine.db.findFirstRow(
              db,
              where: (l) =>
                  l.saleId.equals(sale.id!) & l.productId.equals(entry.key),
            );
            expect(row!.quantity, -m.quantityDelta);
            expect(row.lineTotalMinor, row.quantity * row.unitPriceMinor);
          }
        }
        expect(balance, entry.value);
        expect((await Product.db.findById(db, entry.key))!.onHand, balance);
      }
    }

    test(
      'staff multi-product cart merges lines, replays equivalent intent and protects snapshots',
      () async {
        await receive(3);
        await receive(2, second);
        final request = key();
        final sale = await api.create(
          staff,
          cart([line(second), line(product), line(product, 2)], request),
        );
        expect(sale.lineCount, 2);
        expect(sale.totalMinor, 1000);
        expect(sale.lines.first.quantity, 3);
        expect(sale.currencyCode, 'INR');
        expect(
          (await Sale.db.findById(
            sessions.build(),
            sale.id,
          ))!.createdByMembershipId,
          isNot(actor),
        );
        await endpoints.product.update(
          manager,
          product,
          input('NEW')
            ..name = 'New'
            ..sellingPriceMinor = 199,
        );
        await endpoints.product.archive(manager, product);
        final retry = cart([line(product, 3), line(second)], request);
        expect((await api.create(staff, retry)).id, sale.id);
        await expectLater(
          api.create(manager, retry),
          failure('idempotencyConflict'),
        );
        await expectLater(
          api.create(staff, cart([line(second)], request)),
          failure('idempotencyConflict'),
        );
        final history = await api.get(staff, sale.id);
        expect(history.lines.first.skuSnapshot, 'PEN');
        expect(history.lines.first.productNameSnapshot, 'Pencil');
        expect(history.lines.first.unitPriceMinor, 250);
        expect(history.toString(), isNot(contains('unitCost')));
        expect(history.toString(), isNot(contains('Membership')));
        await check(0, 1, 1, 2);
      },
    );

    test(
      'forged totals and actor fields never reach a sale, price changes conflict on replay',
      () async {
        await receive(4);
        await endpoints.product.update(
          manager,
          product,
          input('PEN')..sellingPriceMinor = 199,
        );
        final command = cart([line(product, 3, 199)]);
        final forged = SaleCommand.fromJson({
          ...command.toJson(),
          'totalMinor': 0,
          'workspaceId': -1,
          'createdByMembershipId': -1,
        });
        final result = await api.create(manager, forged);
        expect(result.totalMinor, 597);
        expect(
          (await Sale.db.findById(
            sessions.build(),
            result.id,
          ))!.createdByMembershipId,
          actor,
        );
        await expectLater(
          api.create(manager, cart([line(product, 3, 200)], command.requestId)),
          failure('idempotencyConflict'),
        );
        await check(1, 0, 1, 1);
      },
    );

    test(
      'rejects missing, inactive, stale or insufficient lines atomically',
      () async {
        await receive(3);
        for (final (item, code) in [
          (line(second), 'insufficientStock'),
          (line(second, 1, 251), 'stalePrice'),
          (line(9007199254740991), 'notFound'),
        ]) {
          await expectLater(
            api.create(manager, cart([line(product), item])),
            failure(code),
          );
        }
        await endpoints.product.archive(manager, second);
        await expectLater(
          api.create(manager, cart([line(second)])),
          failure('inactiveProduct'),
        );
        await check(3, 0, 0, 0);
      },
    );

    test('cart bounds, UUID and conflicting quotes', () async {
      for (final command in [
        cart([]),
        cart([line(product)], 'bad'),
        cart([line(product), line(product, 1, 251)]),
        cart([line(product, 100000), line(product)]),
        cart(List.generate(51, (i) => line(i + 1))),
        for (final n in [-1, 0, 100001]) cart([line(product, n)]),
        for (final price in [-1, 100000001]) cart([line(product, 1, price)]),
        cart([line(0)]),
      ]) {
        await expectLater(
          api.create(staff, command),
          failure('validationFailed'),
        );
      }
      await check(0, 0, 0, 0);
    });

    test(
      'exact paise and aggregate bound before multiplication and addition',
      () async {
        await endpoints.product.update(
          manager,
          product,
          input('PEN')..sellingPriceMinor = 100000000,
        );
        await receive(10001);
        await receive(1, second);
        final max = line(product, 10000, 100000000);
        await expectLater(
          api.create(manager, cart([max, line(second)])),
          failure('validationFailed'),
        );
        await expectLater(
          api.create(manager, cart([line(product, 10001, 100000000)])),
          failure('validationFailed'),
        );
        expect(
          (await api.create(manager, cart([max]))).totalMinor,
          1000000000000,
        );
        await check(1, 1, 1, 1);
      },
    );

    test('workspace isolation, revocation and anonymous access', () async {
      await receive(1);
      final command = cart([line(product)]);
      final sale = await api.create(manager, command);
      await expectLater(api.create(foreign, command), failure('notFound'));
      await expectLater(api.get(foreign, sale.id), failure('notFound'));
      expect((await api.list(foreign, SaleQuery())).items, isEmpty);
      for (final f in [
        () => api.create(sessions, command),
        () => api.get(sessions, sale.id),
        () => api.list(sessions, SaleQuery()),
      ]) {
        await expectLater(
          f(),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      }
      final db = sessions.build();
      final member = await Membership.db.findById(db, actor);
      await Membership.db.updateRow(db, member!..active = false);
      await expectLater(
        api.create(manager, command),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        api.get(manager, sale.id),
        throwsA(isA<AccessDenied>()),
      );
      await expectLater(
        api.list(manager, SaleQuery()),
        throwsA(isA<AccessDenied>()),
      );
      await check(0, 0, 1, 1);
    });

    test('history pages, half-open UTC dates and validation', () async {
      await receive(3);
      final first = await sell();
      final last = await sell();
      final page = await api.list(staff, SaleQuery(limit: 1));
      expect(page.items.single.id, last.id);
      expect(page.hasMore, isTrue);
      expect(
        (await api.list(manager, SaleQuery(offset: 1))).items.single.id,
        first.id,
      );
      expect(
        (await api.list(
          staff,
          SaleQuery(from: first.soldAt, until: last.soldAt),
        )).items.single.id,
        first.id,
      );
      for (final q in [
        SaleQuery(offset: -1),
        SaleQuery(limit: 0),
        SaleQuery(limit: 101),
        SaleQuery(from: last.soldAt, until: first.soldAt),
        SaleQuery(
          from: first.soldAt,
          until: first.soldAt.add(const Duration(days: 91)),
        ),
      ]) {
        await expectLater(api.list(manager, q), failure('validationFailed'));
      }
      await check(1, 0, 2, 2);
    });

    test('concurrent identical requests consume last unit once', () async {
      await receive(1);
      final c = cart([line(product)]);
      Future<SaleDetails> submit() => api.create(staff, c);
      final results = await raceOnProduct(sessions, product, submit, submit);
      expect(
        results.cast<SaleDetails>().map((s) => s.id).toSet(),
        hasLength(1),
      );
      await check(0, 0, 1, 1);
    });

    test('two buyers compete for last unit', () async {
      await receive(1);
      final r = await raceOnProduct(
        sessions,
        product,
        () => sell(),
        () => api.create(staff, cart([line(product)])),
      );
      expect(r.whereType<SaleError>().single.code, 'insufficientStock');
      await check(0, 0, 1, 1);
    });

    test('reverse order overlapping carts serialize', () async {
      await receive(2);
      await receive(2, second);
      final r = await raceOnProduct(
        sessions,
        product,
        () => api.create(manager, cart([line(product), line(second)])),
        () => api.create(staff, cart([line(second), line(product)])),
      );
      expect(r.whereType<SaleDetails>(), hasLength(2));
      await check(0, 0, 2, 4);
    });

    test('sale and adjustment share available stock', () async {
      await receive(2);
      final r = await raceOnProduct(
        sessions,
        product,
        () => sell(),
        () => endpoints.stock.adjust(
          manager,
          AdjustmentCommand(
            productId: product,
            requestId: key(),
            delta: -1,
            reason: 'Count',
          ),
        ),
      );
      expect(r.whereType<SaleDetails>(), hasLength(1));
      expect(r.whereType<MovementResult>(), hasLength(1));
      await check(0, 0, 1, 1);
    });

    test('concurrent price edit preserves balance and sale quote', () async {
      await receive(1);
      final r = await raceOnProduct(
        sessions,
        product,
        () => sell(),
        () => endpoints.product.update(
          manager,
          product,
          input('PEN')..sellingPriceMinor = 251,
        ),
      );
      expect(
        (await endpoints.product.get(staff, product)).sellingPriceMinor,
        251,
      );
      if (r.first is SaleDetails) {
        expect((r.first as SaleDetails).totalMinor, 250);
        await check(0, 0, 1, 1);
      } else {
        expect((r.first as SaleError).code, 'stalePrice');
        await check(1, 0, 0, 0);
      }
    });

    test(
      'movement insert failure rolls back header, lines and both product updates',
      () async {
        await receive(1);
        await receive(1, second);
        await sessions.build().db.unsafeSimpleExecute(
          'ALTER TABLE stock_movement ADD CONSTRAINT test_sale_failure CHECK (type <> \'sale\' OR "productId" <> $second)',
        );
        await expectLater(
          api.create(manager, cart([line(product), line(second)])),
          throwsA(
            isA<DatabaseQueryException>().having(
              (e) => e.constraintName,
              'constraint',
              'test_sale_failure',
            ),
          ),
        );
        await check(1, 1, 0, 0);
      },
    );

    test(
      'deferred database check rejects an incomplete sale at commit',
      () async {
        final db = sessions.build();
        await expectLater(
          Sale.db.insertRow(
            db,
            Sale(
              workspaceId: store,
              requestId: UuidValue.fromString(key()),
              requestFingerprint: 'incomplete',
              createdByMembershipId: actor,
              soldAt: DateTime.now().toUtc(),
              currencyCode: 'INR',
              totalMinor: 250,
              lineCount: 1,
            ),
          ),
          throwsA(
            isA<DatabaseQueryException>().having(
              (e) => e.code,
              'SQL state',
              '23514',
            ),
          ),
        );
        await check(0, 0, 0, 0);
      },
    );

    test('committed receipts cannot be mutated or extended', () async {
      await receive(1);
      final sale = await sell();
      final db = sessions.build();
      for (final table in ['sale', 'sale_line']) {
        for (final action in [
          'UPDATE $table SET id=id',
          'DELETE FROM $table',
        ]) {
          await expectLater(
            db.db.unsafeSimpleExecute('$action WHERE false'),
            throwsA(isA<DatabaseQueryException>()),
          );
        }
      }
      await expectLater(
        SaleLine.db.insertRow(
          db,
          SaleLine(
            workspaceId: store,
            saleId: sale.id,
            productId: second,
            skuSnapshot: 'INK',
            productNameSnapshot: 'Ink',
            quantity: 1,
            unitPriceMinor: 250,
            lineTotalMinor: 250,
          ),
        ),
        throwsA(isA<DatabaseQueryException>()),
      );
      await check(0, 0, 1, 1);
    });

    test(
      'disjoint carts colliding at unique index reconcile after rollback',
      () async {
        await receive(1);
        await receive(1, second);
        await sessions.build().db.unsafeSimpleExecute(r'''
 CREATE FUNCTION gate_sale_insert() RETURNS trigger LANGUAGE plpgsql AS $$
 BEGIN
 PERFORM pg_advisory_xact_lock_shared(82461);
 RETURN NEW;
 END $$;
 CREATE TRIGGER gate_sale_insert BEFORE INSERT ON sale
 FOR EACH ROW EXECUTE FUNCTION gate_sale_insert();
 ''');
        final id = key();
        final r = await raceOnProduct(
          sessions,
          product,
          () => api.create(manager, cart([line(product)], id)),
          () => api.create(manager, cart([line(second)], id)),
          gateInserts: true,
        );
        expect(r.whereType<SaleError>().single.code, 'idempotencyConflict');
        final first =
            r.whereType<SaleDetails>().single.lines.single.productId == product;
        await check(first ? 0 : 1, first ? 1 : 0, 1, 1);
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}
