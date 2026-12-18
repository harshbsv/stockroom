import 'package:stockroom_client/stockroom_client.dart';
export 'package:stockroom_client/stockroom_client.dart'
    show ProductInput, ProductPage, ProductDetails, ProductCategory;

enum ProductStatus { active, lowStock, archived }

extension CategoryLabel on ProductCategory {
  String get label => name[0].toUpperCase() + name.substring(1);
}

class CatalogFailure implements Exception {
  final String message;
  const CatalogFailure(this.message);
}

abstract interface class ProductRepository {
  Future<ProductDetails> get(int id);
  Future<ProductPage> list(
    String query,
    ProductCategory? category,
    ProductStatus status,
    int offset,
    int limit,
  );
  Future<ProductDetails> save(ProductInput input, {int? id});
  Future<void> archive(int id);
}

class ServerpodProductRepository implements ProductRepository {
  final Client _client;
  ServerpodProductRepository(this._client);
  @override
  Future<ProductDetails> get(int id) => _call(() => _client.product.get(id));

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on ProductError catch (e) {
      throw CatalogFailure(e.message);
    } on AccessDenied {
      throw const CatalogFailure(
        'Your workspace permissions have changed. Sign in again.',
      );
    } on ServerpodClientUnauthorized {
      throw const CatalogFailure('Your session expired. Sign in again.');
    } catch (_) {
      throw const CatalogFailure(
        'Could not confirm the request. Check your connection and refresh the catalog.',
      );
    }
  }

  @override
  Future<ProductPage> list(
    String query,
    ProductCategory? category,
    ProductStatus status,
    int offset,
    int limit,
  ) => _call(
    () => _client.product.list(
      query: query,
      category: category,
      archived: status == ProductStatus.archived,
      lowStockOnly: status == ProductStatus.lowStock,
      offset: offset,
      limit: limit,
    ),
  );
  @override
  Future<ProductDetails> save(ProductInput input, {int? id}) => _call(
    () => id == null
        ? _client.product.create(input)
        : _client.product.update(id, input),
  );
  @override
  Future<void> archive(int id) async {
    await _call(() => _client.product.archive(id));
  }
}
