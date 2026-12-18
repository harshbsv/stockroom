import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'stock_service.dart';

class StockEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<MovementResult> receive(Session session, ReceiptCommand command) =>
      StockService(session).receive(command);

  Future<MovementResult> adjust(Session session, AdjustmentCommand command) =>
      StockService(session).adjust(command);

  Future<MovementPage> history(Session session, MovementQuery query) =>
      StockService(session).history(query);
}
