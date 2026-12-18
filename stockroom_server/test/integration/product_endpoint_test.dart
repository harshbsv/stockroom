import 'dart:io';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:test/test.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Catalog RPC', (sessions, endpoints) {
    final api = endpoints.product;
    late TestSessionBuilder manager, staff, other;
    ProductInput sample(String sku) => ProductInput(
      name: 'Blue pencil',
      sku: sku,
      unitCostMinor: 1717,
      sellingPriceMinor: 2999,
      reorderThreshold: 2,
      category: ProductCategory.stationery,
    );
    Future<ProductPage> list(
      TestSessionBuilder caller, {
      String query = '',
      bool archived = false,
      bool low = false,
      ProductCategory? category,
      int offset = 0,
      int limit = 10,
    }) => api.list(
      caller,
      query: query,
      archived: archived,
      lowStockOnly: low,
      category: category,
      offset: offset,
      limit: limit,
    );
    Matcher error(String code) =>
        throwsA(isA<ProductError>().having((e) => e.code, 'code', code));

    setUp(() async {
      final db = sessions.build();
      await db.db.unsafeSimpleExecute(
        await File('sql/001_catalog_constraints.sql').readAsString(),
      );
      final store = await Workspace.db.insertRow(db, Workspace(name: 'Store'));
      final second = await Workspace.db.insertRow(db, Workspace(name: 'Other'));
      Future<TestSessionBuilder> member(
        Workspace workspace,
        MembershipRole role,
      ) async {
        final user = await AuthUser.db.insertRow(db, AuthUser(scopeNames: {}));
        await Membership.db.insertRow(
          db,
          Membership(
            workspaceId: workspace.id!,
            authUserId: user.id!,
            role: role,
          ),
        );
        return sessions.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user.id.toString(),
            {},
          ),
        );
      }

      manager = await member(store, MembershipRole.manager);
      staff = await member(store, MembershipRole.staff);
      other = await member(second, MembershipRole.manager);
    });

    test(
      'manager changes metadata only, archives and reserves the SKU',
      () async {
        final forged = ProductInput.fromJson({
          ...sample(' ab_9 ').toJson(),
          'onHand': 55,
          'workspaceId': -1,
          'isActive': false,
        });
        final row = await api.create(manager, forged);
        expect(row.sku, 'AB_9');
        expect(row.onHand, 0);
        expect(row.isActive, isTrue);
        expect(row.unitCostMinor, 1717);
        expect(forged.toJson(), isNot(contains('onHand')));
        final edited = await api.update(
          manager,
          row.id,
          forged..name = 'New name',
        );
        expect(edited.name, 'New name');
        expect(edited.onHand, 0);
        expect((await api.archive(manager, row.id)).isActive, isFalse);
        expect((await list(manager)).total, 0);
        expect((await list(manager, archived: true)).items.single.id, row.id);
        await expectLater(
          api.update(manager, row.id, forged),
          error('validation'),
        );
        await expectLater(
          api.create(manager, sample('AB_9')),
          error('duplicateSku'),
        );
      },
    );

    test('staff projections omit costs and reject every write', () async {
      final input = sample('SAFE');
      final row = await api.create(manager, input);
      final page = await list(staff);
      expect(page.items.single.sellingPriceMinor, 2999);
      for (final item in [page.items.single, await api.get(staff, row.id)]) {
        expect(item.toJsonForProtocol().containsKey('unitCostMinor'), isFalse);
      }
      final denied = throwsA(isA<AccessDenied>());
      await expectLater(api.create(staff, input), denied);
      await expectLater(api.update(staff, row.id, input), denied);
      await expectLater(api.archive(staff, row.id), denied);
    });

    test('anonymous and foreign workspace calls cannot access rows', () async {
      await expectLater(
        list(sessions),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      final input = sample('LOCAL');
      final row = await api.create(manager, input);
      expect((await list(other)).total, 0);
      await expectLater(api.get(other, row.id), error('notFound'));
      await expectLater(api.update(other, row.id, input), error('notFound'));
      await expectLater(api.archive(other, row.id), error('notFound'));
      await api.create(other, input);
      expect((await list(manager)).total, 1);
    });

    test(
      'normalization, duplicate edits, boundaries and invalid values',
      () async {
        await api.create(manager, sample('ABC'));
        final row = await api.create(manager, sample('XYZ'));
        await expectLater(
          api.update(manager, row.id, sample(' abc ')),
          error('duplicateSku'),
        );
        expect((await api.get(manager, row.id)).sku, 'XYZ');
        for (final bad in [
          sample('a b'),
          sample('x' * 41),
          sample('V')..name = '  ',
          sample('V')..description = 'x' * 501,
          sample('V')..unitCostMinor = -1,
          sample('V')..sellingPriceMinor = 100000001,
          sample('V')..reorderThreshold = -1,
        ]) {
          await expectLater(api.create(manager, bad), error('validation'));
        }
        await expectLater(list(manager, limit: 101), error('validation'));
        await expectLater(list(manager, offset: -1), error('validation'));
      },
    );

    test('literal search, category, low stock and stable paging', () async {
      final first = await api.create(manager, sample('A_1'));
      final second = await api.create(
        manager,
        sample('AB1')..category = ProductCategory.home,
      );
      expect((await list(manager, query: 'a_')).items.single.id, first.id);
      expect((await list(manager, query: '%')).total, 0);
      expect((await list(manager, query: 'BLUE', low: true)).total, 2);
      expect(
        (await list(manager, category: ProductCategory.home)).items.single.id,
        second.id,
      );
      final page = await list(manager, offset: 1, limit: 1);
      expect(page.total, 2);
      expect(page.items.single.id, second.id);
    });
  }, rollbackDatabase: RollbackDatabase.disabled);
}
