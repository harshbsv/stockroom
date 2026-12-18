import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'product_service.dart';

class ProductEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<ProductPage> list(
    Session session, {
    String query = '',
    bool archived = false,
    bool lowStockOnly = false,
    ProductCategory? category,
    int offset = 0,
    int limit = 25,
  }) => ProductService(
    session,
  ).list(query, archived, lowStockOnly, category, offset, limit);

  Future<ProductDetails> get(Session session, int id) =>
      ProductService(session).get(id);
  Future<ProductDetails> create(Session session, ProductInput input) =>
      ProductService(session).save(input);
  Future<ProductDetails> update(Session session, int id, ProductInput input) =>
      ProductService(session).save(input, id: id);
  Future<ProductDetails> archive(Session session, int id) =>
      ProductService(session).archive(id);
}
