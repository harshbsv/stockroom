import 'dart:async';
import 'package:stockroom_client/stockroom_client.dart';
import 'package:stockroom/features/inventory/inventory_repository.dart';
import 'package:stockroom/features/inventory/pending_store.dart';

InventoryRepository fakeInventory([FakeStock? endpoint]) =>
    InventoryRepository(endpoint ?? FakeStock(), PendingStore('test'));

class FakeStock implements EndpointStock {
  final receipts = <ReceiptCommand>[];
  final movements = <MovementResult>[];
  MovementQuery? query;
  bool offline = false, more = false;
  Completer<void>? gate;
  @override
  Future<MovementPage> history(MovementQuery q) async {
    query = q;
    if (offline) throw TimeoutException('offline');
    return MovementPage(items: movements, hasMore: more);
  }

  @override
  Future<MovementResult> receive(ReceiptCommand c) async {
    receipts.add(c);
    await gate?.future;
    if (receipts.first.requestId == c.requestId && movements.isNotEmpty) {
      return movements.first;
    }
    final m = record(c.quantity, c.reason);
    if (offline) throw TimeoutException('lost response');
    return m;
  }

  @override
  Future<MovementResult> adjust(AdjustmentCommand c) async =>
      record(c.delta, c.reason, adjustment: true);
  MovementResult record(int delta, String? reason, {bool adjustment = false}) {
    final before = movements.firstOrNull?.quantityAfter ?? 0;
    if (before + delta < 0) {
      throw StockError(code: 'insufficient', message: 'Insufficient stock');
    }
    final m = MovementResult(
      id: movements.length + 1,
      productId: 1,
      actorMembershipId: 1,
      type: adjustment ? MovementType.adjustment : MovementType.receipt,
      quantityDelta: delta,
      quantityBefore: before,
      quantityAfter: before + delta,
      reason: reason,
      createdAt: DateTime.utc(2026, 12, 18),
    );
    movements.insert(0, m);
    return m;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
