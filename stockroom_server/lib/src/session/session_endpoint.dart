import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'authorization.dart';

class SessionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<SessionContext> me(Session session) async {
    final caller = await Authorization.resolve(session);
    final workspace = await Workspace.db.findById(session, caller.workspaceId);
    if (workspace == null) {
      throw AccessDenied(message: 'Workspace access denied.');
    }
    return SessionContext(
      membershipId: caller.membershipId,
      workspaceName: workspace.name,
      currencyCode: workspace.currencyCode,
      timeZone: workspace.timeZone,
      role: caller.role,
    );
  }
}
