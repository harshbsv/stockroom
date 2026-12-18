import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';

/// Request-scoped. Always filter reads and writes by workspaceId, including
/// lookups by primary key. Re-resolve for each call, never cache this on a JWT.
class Authorization {
  final int membershipId;
  final int workspaceId;
  final MembershipRole role;

  Authorization._(Membership member)
    : membershipId = member.id!,
      workspaceId = member.workspaceId,
      role = member.role;

  static Never _deny() =>
      throw AccessDenied(message: 'Workspace access denied.');

  static Future<Authorization> resolve(
    Session session, {
    bool managerOnly = false,
    Transaction? transaction,
  }) async {
    final identity = session.authenticated;
    if (identity == null) _deny();
    final members = await Membership.db.find(
      session,
      where: (m) =>
          m.authUserId.equals(identity.authUserId) & m.active.equals(true),
      limit: 2,
      // Hold the verified role stable until a transactional write commits.
      lockMode: transaction == null ? null : LockMode.forShare,
      transaction: transaction,
    );
    if (members.length != 1) _deny();
    final member = members.single;
    if (managerOnly && member.role != MembershipRole.manager) _deny();
    return Authorization._(member);
  }

  void requireWorkspace(int resourceWorkspaceId) {
    if (resourceWorkspaceId != workspaceId) _deny();
  }
}
