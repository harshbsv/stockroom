import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../session/authorization.dart';

class ProductService {
  final Session session;
  ProductService(this.session);

  static Never _invalid(String message) =>
      throw ProductError(code: 'validation', message: message);

  static Product validated(int workspaceId, ProductInput input) {
    final sku = input.sku.trim();
    final name = input.name.trim();
    final description = input.description?.trim();
    if (!RegExp(r'^[a-zA-Z0-9_.-]{1,40}$').hasMatch(sku)) {
      _invalid(
        'Use 1–40 letters, numbers, dots, underscores or hyphens for the SKU.',
      );
    }
    if (name.isEmpty || name.length > 120 || name.contains('\x00')) {
      _invalid('Enter a name up to 120 characters.');
    }
    if ((description?.length ?? 0) > 500 ||
        (description?.contains('\x00') ?? false)) {
      _invalid('Enter a description up to 500 characters.');
    }
    if ([
      input.unitCostMinor,
      input.sellingPriceMinor,
    ].any((p) => p < 0 || p > 100000000)) {
      _invalid('Prices must be between ₹0 and ₹10,00,000.');
    }
    if (input.reorderThreshold < 0 || input.reorderThreshold > 1000000) {
      _invalid('Use a threshold between 0 and 1,000,000.');
    }
    return Product(
      workspaceId: workspaceId,
      sku: sku.toUpperCase(),
      name: name,
      description: description == '' ? null : description,
      category: input.category,
      unitCostMinor: input.unitCostMinor,
      sellingPriceMinor: input.sellingPriceMinor,
      reorderThreshold: input.reorderThreshold,
    );
  }

  ProductDetails _details(Product p, Authorization scope) => ProductDetails(
    id: p.id!,
    name: p.name,
    sku: p.sku,
    description: p.description,
    category: p.category,
    unitCostMinor: scope.role == MembershipRole.manager
        ? p.unitCostMinor
        : null,
    sellingPriceMinor: p.sellingPriceMinor,
    reorderThreshold: p.reorderThreshold,
    onHand: p.onHand,
    isActive: p.isActive,
  );

  Future<ProductPage> list(
    String query,
    bool archived,
    bool lowStockOnly,
    ProductCategory? category,
    int offset,
    int limit,
  ) async {
    final scope = await Authorization.resolve(session);
    if (query.length > 120 ||
        query.contains('\x00') ||
        offset < 0 ||
        offset > 9007199254740991 ||
        limit < 1 ||
        limit > 100) {
      _invalid('Invalid search or page size.');
    }
    final literal = query
        .trim()
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    Expression filter(ProductTable t) {
      Expression match =
          t.workspaceId.equals(scope.workspaceId) &
          t.isActive.equals(!archived);
      if (category != null) match = match & t.category.equals(category);
      if (lowStockOnly) {
        match =
            match & t.isActive.equals(true) & (t.onHand <= t.reorderThreshold);
      }
      if (literal.isNotEmpty) {
        match =
            match & (t.sku.ilike('%$literal%') | t.name.ilike('%$literal%'));
      }
      return match;
    }

    final rows = await Product.db.find(
      session,
      where: filter,
      offset: offset,
      limit: limit,
      orderByList: (t) => [t.name.asc(), t.id.asc()],
    );
    return ProductPage(
      items: rows.map((p) => _details(p, scope)).toList(),
      total: await Product.db.count(session, where: filter),
    );
  }

  Future<Product> _find(Authorization scope, int id, [Transaction? tx]) async {
    final row = await Product.db.findFirstRow(
      session,
      where: (t) => t.workspaceId.equals(scope.workspaceId) & t.id.equals(id),
      transaction: tx,
      lockMode: tx == null ? null : LockMode.forUpdate,
    );
    if (row == null) {
      throw ProductError(code: 'notFound', message: 'Product not found.');
    }
    return row;
  }

  Future<ProductDetails> get(int id) async {
    final scope = await Authorization.resolve(session);
    return _details(await _find(scope, id), scope);
  }

  Future<ProductDetails> save(ProductInput input, {int? id}) async {
    try {
      return await session.db.transaction((tx) async {
        final scope = await Authorization.resolve(
          session,
          managerOnly: true,
          transaction: tx,
        );
        final values = validated(scope.workspaceId, input);
        if (id == null) {
          return _details(
            await Product.db.insertRow(session, values, transaction: tx),
            scope,
          );
        }
        final row = await _find(scope, id, tx);
        if (!row.isActive) _invalid('Archived products cannot be edited.');
        row
          ..name = values.name
          ..sku = values.sku
          ..description = values.description
          ..category = values.category
          ..unitCostMinor = values.unitCostMinor
          ..sellingPriceMinor = values.sellingPriceMinor
          ..reorderThreshold = values.reorderThreshold
          ..updatedAt = DateTime.now().toUtc();
        return _details(
          await Product.db.updateRow(
            session,
            row,
            transaction: tx,
            columns: (t) => [
              t.name,
              t.sku,
              t.description,
              t.category,
              t.unitCostMinor,
              t.sellingPriceMinor,
              t.reorderThreshold,
              t.updatedAt,
            ],
          ),
          scope,
        );
      });
    } on DatabaseQueryException catch (e) {
      if (e.code == '23505' && e.constraintName == 'product_workspace_sku') {
        throw ProductError(
          code: 'duplicateSku',
          message: 'This SKU is already used, possibly by an archived product.',
        );
      }
      rethrow;
    }
  }

  Future<ProductDetails> archive(int id) => session.db.transaction((tx) async {
    final scope = await Authorization.resolve(
      session,
      managerOnly: true,
      transaction: tx,
    );
    final row = await _find(scope, id, tx);
    if (!row.isActive) return _details(row, scope);
    if (row.onHand != 0) {
      _invalid('Only products with zero stock can be archived.');
    }
    row
      ..isActive = false
      ..updatedAt = DateTime.now().toUtc();
    return _details(
      await Product.db.updateRow(
        session,
        row,
        transaction: tx,
        columns: (t) => [t.isActive, t.updatedAt],
      ),
      scope,
    );
  });
}
