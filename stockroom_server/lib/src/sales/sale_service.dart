import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../session/authorization.dart';
import 'cart.dart';

Never _fail(String code, String message) =>
    throw SaleError(code: code, message: message);

class SaleService {
  final Session session;
  SaleService(this.session);

  Future<SaleDetails> create(SaleCommand command) async {
    try {
      return await session.db.transaction((tx) async {
        final scope = await Authorization.resolve(session, transaction: tx);
        final cart = Cart(command, scope.membershipId);
        final original = await _replay(tx, scope, cart);
        if (original != null) return original;

        // PostgreSQL takes row locks in this order for every overlapping cart.
        final products = await Product.db.find(
          session,
          where: (p) =>
              p.workspaceId.equals(scope.workspaceId) &
              p.id.inSet(cart.items.keys.toSet()),
          orderBy: (p) => p.id,
          lockMode: LockMode.forUpdate,
          transaction: tx,
        );
        // A matching sale could have consumed the last unit while we waited.
        final committed = await _replay(tx, scope, cart);
        if (committed != null) return committed;
        if (products.length != cart.items.length) {
          _fail('notFound', 'Product not found.');
        }
        return _record(tx, scope, cart, products);
      });
    } on DatabaseQueryException catch (e) {
      if (e.code != '23505' || e.constraintName != 'sale_workspace_request') {
        rethrow;
      }
      // Disjoint carts can race on the key without sharing any product lock.
      // The failed transaction has rolled back before opening this one.
      return session.db.transaction((tx) async {
        final scope = await Authorization.resolve(session, transaction: tx);
        return await _replay(tx, scope, Cart(command, scope.membershipId)) ??
            _fail('conflict', 'Could not verify the previous sale.');
      });
    }
  }

  Future<SaleDetails?> _replay(
    Transaction tx,
    Authorization scope,
    Cart cart,
  ) async {
    final sale = await Sale.db.findFirstRow(
      session,
      where: (s) =>
          s.workspaceId.equals(scope.workspaceId) &
          s.requestId.equals(cart.key),
      transaction: tx,
    );
    if (sale == null) return null;
    if (sale.requestFingerprint != cart.fingerprint) {
      _fail(
        'idempotencyConflict',
        'This request ID was used for another sale.',
      );
    }
    return _details(sale, tx);
  }

  Future<SaleDetails> _record(
    Transaction tx,
    Authorization scope,
    Cart cart,
    List<Product> products,
  ) async {
    var total = 0;
    final snapshots = <SaleLineDetails>[];
    for (final p in products) {
      final item = cart.items[p.id]!;
      if (!p.isActive) {
        _fail('inactiveProduct', 'Archived products cannot be sold.');
      }
      final price = p.sellingPriceMinor;
      if (price != item.price) {
        _fail('stalePrice', 'A price changed. Review the cart.');
      }
      if (p.onHand < item.quantity) {
        _fail('insufficientStock', 'Insufficient stock for this sale.');
      }
      // Bound multiplication and addition before either operation.
      if (price > (maxSaleTotal - total) ~/ item.quantity) {
        invalidSale('Sale total exceeds the limit.');
      }
      final subtotal = price * item.quantity;
      total += subtotal;
      snapshots.add(
        SaleLineDetails(
          productId: p.id!,
          skuSnapshot: p.sku,
          productNameSnapshot: p.name,
          quantity: item.quantity,
          unitPriceMinor: price,
          lineTotalMinor: subtotal,
        ),
      );
    }
    final now = DateTime.now().toUtc();
    final sale = await Sale.db.insertRow(
      session,
      Sale(
        workspaceId: scope.workspaceId,
        requestId: cart.key,
        requestFingerprint: cart.fingerprint,
        createdByMembershipId: scope.membershipId,
        soldAt: now,
        currencyCode: 'INR',
        totalMinor: total,
        lineCount: snapshots.length,
      ),
      transaction: tx,
    );
    await SaleLine.db.insert(session, [
      for (final line in snapshots)
        SaleLine(
          workspaceId: scope.workspaceId,
          saleId: sale.id!,
          productId: line.productId,
          skuSnapshot: line.skuSnapshot,
          productNameSnapshot: line.productNameSnapshot,
          quantity: line.quantity,
          unitPriceMinor: line.unitPriceMinor,
          lineTotalMinor: line.lineTotalMinor,
        ),
    ], transaction: tx);
    final movements = <StockMovement>[];
    for (final p in products) {
      final before = p.onHand;
      final quantity = cart.items[p.id]!.quantity;
      p
        ..onHand = before - quantity
        ..updatedAt = now;
      movements.add(
        StockMovement(
          workspaceId: scope.workspaceId,
          productId: p.id!,
          actorMembershipId: scope.membershipId,
          type: MovementType.sale,
          saleId: sale.id,
          quantityBefore: before,
          quantityDelta: -quantity,
          quantityAfter: p.onHand,
          createdAt: now,
        ),
      );
    }
    await Product.db.update(
      session,
      products,
      columns: (p) => [p.onHand, p.updatedAt],
      transaction: tx,
    );
    await StockMovement.db.insert(session, movements, transaction: tx);
    return _receipt(sale, snapshots);
  }

  Future<SaleDetails> get(int id) async {
    final scope = await Authorization.resolve(session);
    if (id < 1 || id > maxExactId) invalidSale('Invalid sale ID.');
    final sale = await Sale.db.findFirstRow(
      session,
      where: (s) => s.workspaceId.equals(scope.workspaceId) & s.id.equals(id),
    );
    if (sale == null) _fail('notFound', 'Sale not found.');
    return _details(sale, null);
  }

  Future<SaleDetails> _details(Sale sale, Transaction? tx) async {
    final lines = await SaleLine.db.find(
      session,
      where: (l) =>
          l.workspaceId.equals(sale.workspaceId) & l.saleId.equals(sale.id!),
      orderBy: (l) => l.productId,
      transaction: tx,
    );
    return _receipt(sale, [
      for (final l in lines)
        SaleLineDetails(
          productId: l.productId,
          skuSnapshot: l.skuSnapshot,
          productNameSnapshot: l.productNameSnapshot,
          quantity: l.quantity,
          unitPriceMinor: l.unitPriceMinor,
          lineTotalMinor: l.lineTotalMinor,
        ),
    ]);
  }

  SaleDetails _receipt(Sale s, List<SaleLineDetails> lines) => SaleDetails(
    id: s.id!,
    soldAt: s.soldAt.toUtc(),
    currencyCode: s.currencyCode,
    totalMinor: s.totalMinor,
    lineCount: s.lineCount,
    lines: lines,
  );

  Future<SalePage> list(SaleQuery query) async {
    final scope = await Authorization.resolve(session);
    final start = query.from?.toUtc();
    final end = query.until?.toUtc();
    if (query.limit < 1 ||
        query.limit > 100 ||
        query.offset < 0 ||
        query.offset > maxExactId ||
        (start != null &&
            end != null &&
            (!start.isBefore(end) ||
                end.difference(start) > const Duration(days: 90)))) {
      invalidSale('Use a valid page and a date range of at most 90 days.');
    }
    final rows = await Sale.db.find(
      session,
      where: (s) {
        Expression filter = s.workspaceId.equals(scope.workspaceId);
        if (start != null) filter = filter & (s.soldAt >= start);
        if (end != null) filter = filter & (s.soldAt < end);
        return filter;
      },
      orderByList: (s) => [s.soldAt.desc(), s.id.desc()],
      offset: query.offset,
      limit: query.limit + 1,
    );
    return SalePage(
      hasMore: rows.length > query.limit,
      items: [
        for (final s in rows.take(query.limit))
          SaleSummary(
            id: s.id!,
            soldAt: s.soldAt.toUtc(),
            currencyCode: s.currencyCode,
            totalMinor: s.totalMinor,
            lineCount: s.lineCount,
          ),
      ],
    );
  }
}
