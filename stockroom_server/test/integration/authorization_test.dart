import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:stockroom_server/src/session/authorization.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Workspace authorization', (sessions, endpoints) {
    test('session.me requires authentication', () async {
      await expectLater(
        endpoints.session.me(sessions),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    for (final role in MembershipRole.values) {
      test('${role.name} access follows current database membership', () async {
        final db = sessions.build();
        final user = await AuthUser.db.insertRow(db, AuthUser(scopeNames: {}));
        final caller = sessions.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user.id.toString(),
            {},
          ),
        );
        final denied = throwsA(isA<AccessDenied>());
        await expectLater(endpoints.session.me(caller), denied);
        final store = await Workspace.db.insertRow(
          db,
          Workspace(name: 'Local'),
        );
        final other = await Workspace.db.insertRow(
          db,
          Workspace(name: 'Other'),
        );
        final member = await Membership.db.insertRow(
          db,
          Membership(workspaceId: store.id!, authUserId: user.id!, role: role),
        );
        final context = await endpoints.session.me(caller);
        expect(context.membershipId, member.id);
        expect(context.role, role);
        expect(context.workspaceName, store.name);
        final scope = await Authorization.resolve(caller.build());
        scope.requireWorkspace(store.id!);
        expect(
          () => scope.requireWorkspace(other.id!),
          throwsA(isA<AccessDenied>()),
        );
        final restricted = Authorization.resolve(
          caller.build(),
          managerOnly: true,
        );
        if (role == MembershipRole.manager) {
          expect((await restricted).workspaceId, store.id);
        } else {
          await expectLater(restricted, denied);
        }
        await Membership.db.updateRow(db, member..active = false);
        await expectLater(endpoints.session.me(caller), denied);
      });
    }
  });
}
