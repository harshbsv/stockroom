import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'sale_service.dart';

class SaleEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<SaleDetails> create(Session session, SaleCommand command) =>
      SaleService(session).create(command);

  Future<SaleDetails> get(Session session, int saleId) =>
      SaleService(session).get(saleId);

  Future<SalePage> list(Session session, SaleQuery query) =>
      SaleService(session).list(query);
}
