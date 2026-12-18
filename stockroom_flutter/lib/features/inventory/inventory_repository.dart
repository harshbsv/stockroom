import 'package:stockroom_client/stockroom_client.dart';
import 'pending_store.dart';
export 'package:stockroom_client/stockroom_client.dart'
    show MovementResult, MovementPage, MovementType, MovementQuery;

class InventoryFailure implements Exception {
  final String message;
  final bool uncertain;
  final bool rejectedByLedger;
  const InventoryFailure(
    this.message, {
    this.uncertain = false,
    this.rejectedByLedger = false,
  });
}

class InventoryRepository {
  final EndpointStock _stock;
  final PendingStore store;
  InventoryRepository(this._stock, this.store);

  Future<MovementPage> history(MovementQuery query) async {
    try {
      return await _stock.history(query);
    } on StockError catch (e) {
      throw InventoryFailure(e.message);
    } on AccessDenied {
      throw const InventoryFailure('Manager access is required.');
    } catch (_) {
      throw const InventoryFailure(
        'Could not load movements. Check your connection and retry.',
      );
    }
  }

  Future<MovementResult> submit(StockIntent intent) async {
    try {
      if (intent.receipt) {
        return await _stock.receive(
          ReceiptCommand(
            productId: intent.productId,
            quantity: intent.delta,
            requestId: intent.requestId,
            reason: intent.reason.isEmpty ? null : intent.reason,
          ),
        );
      }
      return await _stock.adjust(
        AdjustmentCommand(
          productId: intent.productId,
          delta: intent.delta,
          requestId: intent.requestId,
          reason: intent.reason,
        ),
      );
    } on StockError catch (e) {
      throw InventoryFailure(e.message, rejectedByLedger: true);
    } on AccessDenied {
      throw const InventoryFailure('Manager access is required.');
    } on ServerpodClientUnauthorized {
      throw const InventoryFailure('Session expired. Sign in again.');
    } catch (_) {
      // A timeout or proxy error does not prove PostgreSQL rolled back.
      throw const InventoryFailure(
        'The server response could not be confirmed.',
        uncertain: true,
      );
    }
  }
}
