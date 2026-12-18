import 'dart:convert';
import 'dart:io';

import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../generated/protocol.dart';
import '../generated/serverpod.dart';

/// Explicit local opt-in. Never adopt a previously registered email, change
/// an existing password, or restore a revoked membership on a rerun.
Future<void> provisionDevelopmentAccounts(Serverpod pod) async {
  if (pod.runMode != ServerpodRunMode.development) return;
  final request = File('.dart_tool/provision.json');
  if (!await request.exists()) return;
  final credentials =
      jsonDecode(await request.readAsString()) as Map<String, dynamic>;
  const name = 'Cedar & Finch Supply';
  await pod.withSession((session) async {
    await requireLocalDatabase(session);
    await session.db.transaction((tx) async {
      final existing = await Workspace.db.find(
        session,
        where: (w) => w.name.equals(name),
        transaction: tx,
      );
      final workspace = existing.isEmpty
          ? await Workspace.db.insertRow(
              session,
              Workspace(name: name),
              transaction: tx,
            )
          : existing.single;
      final auth = AuthServices.instance;
      for (final role in MembershipRole.values) {
        final email = '${role.name}@stockroom.example';
        final password = credentials[role.name] as String;
        if (password.length < 16 ||
            credentials['manager'] == credentials['staff']) {
          throw StateError(
            'Use distinct development passwords of at least 16 characters.',
          );
        }
        final account = await EmailAccount.db.findFirstRow(
          session,
          where: (a) => a.email.equals(email),
          transaction: tx,
        );
        if (account != null) {
          final member = await Membership.db.findFirstRow(
            session,
            where: (m) =>
                m.authUserId.equals(account.authUserId) &
                m.workspaceId.equals(workspace.id!),
            transaction: tx,
          );
          if (member == null || member.role != role || !member.active) {
            throw StateError(
              'Account conflict. Refusing to grant or change access.',
            );
          }
          continue;
        }
        final user = await auth.authUsers.create(session, transaction: tx);
        await auth.emailIdp.admin.createEmailAuthentication(
          session,
          authUserId: user.id,
          email: email,
          password: password,
          transaction: tx,
        );
        await Membership.db.insertRow(
          session,
          Membership(
            workspaceId: workspace.id!,
            authUserId: user.id,
            role: role,
          ),
          transaction: tx,
        );
      }
    });
  }, enableLogging: false);
  await request.delete();
}

Future<void> requireLocalDatabase(Session session) async {
  final db = await session.db.unsafeSimpleQuery(
    'SELECT current_database(), current_setting(\'data_directory\')',
  );
  if (db.single[0] != 'stockroom' ||
      db.single[1] !=
          Directory(
            '.serverpod/development/pgdata',
          ).resolveSymbolicLinksSync()) {
    throw StateError('Provisioning requires the local development database.');
  }
}
