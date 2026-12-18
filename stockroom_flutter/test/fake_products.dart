import 'package:stockroom/features/products/product_repository.dart';

ProductDetails sample({
  int id = 1,
  String name = 'Canvas tote',
  int stock = 0,
}) => ProductDetails(
  id: id,
  name: name,
  sku: 'ACC-$id',
  category: ProductCategory.accessories,
  unitCostMinor: 12500,
  sellingPriceMinor: 19999,
  onHand: stock,
  reorderThreshold: 2,
  isActive: true,
);

class FakeProducts implements ProductRepository {
  int stock = 0;
  @override
  Future<ProductDetails> get(int id) async => sample(id: id, stock: stock);
  ProductInput? saved;
  int? archived;
  bool fail = false;
  @override
  Future<ProductPage> list(
    String query,
    ProductCategory? category,
    ProductStatus status,
    int offset,
    int limit,
  ) async {
    if (fail) throw const CatalogFailure('Offline');
    return ProductPage(items: [sample(stock: stock)], total: 1);
  }

  @override
  Future<ProductDetails> save(ProductInput input, {int? id}) async {
    if (fail) throw const CatalogFailure('Duplicate SKU');
    saved = input;
    return sample();
  }

  @override
  Future<void> archive(int id) async {
    archived = id;
  }
}
