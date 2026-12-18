import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'dashboard_service.dart';

class DashboardEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<DashboardSummary> summary(Session session) =>
      DashboardService(session).summary();
}
