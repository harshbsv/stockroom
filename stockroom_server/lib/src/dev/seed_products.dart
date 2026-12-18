import 'dart:io';
import '../catalog/product_service.dart';
import '../generated/protocol.dart';
import '../generated/serverpod.dart';
import 'provision.dart';

const _samples = [
  ('PAP-001', 'Grid notebook', ProductCategory.stationery, 9500, 14900),
  ('PAP-002', 'Ink pen set', ProductCategory.stationery, 12000, 18950),
  ('PAP-003', 'Desk planner', ProductCategory.stationery, 15500, 24500),
  ('PAP-004', 'Pocket journal', ProductCategory.stationery, 6000, 9900),
  ('PAP-005', 'Binder clips', ProductCategory.stationery, 3500, 5500),
  ('KIT-001', 'Stoneware mug', ProductCategory.kitchen, 18500, 29500),
  ('KIT-002', 'Bamboo spatula', ProductCategory.kitchen, 8500, 14500),
  ('KIT-003', 'Tea strainer', ProductCategory.kitchen, 4500, 8950),
  ('KIT-004', 'Linen napkin set', ProductCategory.kitchen, 18000, 32500),
  ('KIT-005', 'Glass storage jar', ProductCategory.kitchen, 9500, 17500),
  ('HOM-001', 'Cotton cushion cover', ProductCategory.home, 21000, 39500),
  ('HOM-002', 'Woven basket', ProductCategory.home, 29000, 49900),
  ('HOM-003', 'Clay planter', ProductCategory.home, 11500, 19900),
  ('HOM-004', 'Cedar candle', ProductCategory.home, 16500, 27500),
  ('HOM-005', 'Oak photo frame', ProductCategory.home, 17500, 29900),
  ('ACC-001', 'Canvas tote', ProductCategory.accessories, 13500, 22500),
  ('ACC-002', 'Travel pouch', ProductCategory.accessories, 11000, 19500),
  ('ACC-003', 'Brass key ring', ProductCategory.accessories, 5000, 9950),
  ('ACC-004', 'Card sleeve', ProductCategory.accessories, 7000, 12900),
  ('ACC-005', 'Cable organiser', ProductCategory.accessories, 4000, 7900),
];

Future<void> seedDevelopmentProducts(Serverpod pod) async {
  if (pod.runMode != ServerpodRunMode.development) return;
  final request = File('.dart_tool/seed-products');
  if (!await request.exists()) return;
  await pod.withSession((session) async {
    await requireLocalDatabase(session);
    await session.db.transaction((tx) async {
      final stores = await Workspace.db.find(
        session,
        where: (w) => w.name.equals('Cedar & Finch Supply'),
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      final workspaceId = stores.single.id!;
      for (final (sku, name, category, cost, price) in _samples) {
        final existing = await Product.db.findFirstRow(
          session,
          where: (p) => p.workspaceId.equals(workspaceId) & p.sku.equals(sku),
          transaction: tx,
        );
        if (existing != null) continue;
        final product = ProductService.validated(
          workspaceId,
          ProductInput(
            sku: sku,
            name: name,
            category: category,
            unitCostMinor: cost,
            sellingPriceMinor: price,
            reorderThreshold: 5,
          ),
        );
        await Product.db.insertRow(session, product, transaction: tx);
      }
    });
  });
  await request.delete();
}
