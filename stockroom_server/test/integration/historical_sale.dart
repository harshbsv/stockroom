import 'package:serverpod/serverpod.dart';
import 'package:stockroom_server/src/generated/protocol.dart';

// Synthetic historical fixture. Insert a balanced 0 -> 1 -> 0 ledger
// in one transaction, without editing any committed sale timestamps.
Future<int> insertHistoricalSale(
  Session db,
  Membership actor,
  DateTime time,
  int price,
) async {
  final workspace = actor.workspaceId;
  String key() => const Uuid().v4();
  return db.db.transaction((tx) async {
    final received = time.subtract(const Duration(seconds: 1));
    final product = await Product.db.insertRow(
      db,
      Product(
        workspaceId: workspace,
        sku: key().toUpperCase(),
        name: 'Archive sample',
        sellingPriceMinor: price,
        unitCostMinor: 0,
        reorderThreshold: 0,
        createdAt: received,
        updatedAt: time,
      ),
      transaction: tx,
    );
    final sale = await Sale.db.insertRow(
      db,
      Sale(
        workspaceId: workspace,
        createdByMembershipId: actor.id!,
        requestId: UuidValue.fromString(key()),
        requestFingerprint: 'fixture',
        soldAt: time,
        totalMinor: price,
        currencyCode: 'INR',
        lineCount: 1,
      ),
      transaction: tx,
    );
    await SaleLine.db.insertRow(
      db,
      SaleLine(
        workspaceId: workspace,
        saleId: sale.id!,
        productId: product.id!,
        skuSnapshot: product.sku,
        productNameSnapshot: product.name,
        quantity: 1,
        unitPriceMinor: price,
        lineTotalMinor: price,
      ),
      transaction: tx,
    );
    await StockMovement.db.insert(db, [
      StockMovement(
        workspaceId: workspace,
        actorMembershipId: actor.id!,
        productId: product.id!,
        type: MovementType.receipt,
        quantityBefore: 0,
        quantityAfter: 1,
        quantityDelta: 1,
        manualRequestId: UuidValue.fromString(key()),
        requestFingerprint: 'fixture',
        createdAt: received,
      ),
      StockMovement(
        workspaceId: workspace,
        actorMembershipId: actor.id!,
        productId: product.id!,
        type: MovementType.sale,
        quantityBefore: 1,
        quantityAfter: 0,
        quantityDelta: -1,
        saleId: sale.id,
        createdAt: time,
      ),
    ], transaction: tx);
    return sale.id!;
  });
}
