import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../session/authorization.dart';

Never _fail(String code, String message) =>
    throw StockError(code: code, message: message);

/// Immutable snapshot of the caller's intent, including normalized reason.
/// Keep the versioned encoding stable so earlier requests remain replayable.
class _Change {
  final MovementType type;
  final int productId;
  final int delta;
  final String requestId;
  final String? reason;

  _Change(this.type, this.productId, this.delta, this.requestId, String? text)
    : reason = text == null || text.trim().isEmpty ? null : text.trim();

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  UuidValue validate() {
    if (!_uuid.hasMatch(requestId) ||
        productId <= 0 ||
        productId > 9007199254740991) {
      _fail('validation', 'Provide a valid request UUID and product ID.');
    }
    if (delta < -100000 ||
        delta > 100000 ||
        delta == 0 ||
        (type == MovementType.receipt && delta < 0)) {
      _fail(
        'validation',
        'Use 1–100,000 units. Only adjustments may be negative.',
      );
    }
    if (type == MovementType.adjustment && reason == null) {
      _fail('validation', 'A reason is required for adjustments.');
    }
    if ((reason?.length ?? 0) > 500 || (reason?.contains('\x00') ?? false)) {
      _fail('validation', 'Use a reason of at most 500 characters.');
    }
    return UuidValue.fromString(requestId);
  }

  String fingerprint(int actor) =>
      jsonEncode([1, actor, type.name, productId, delta, reason]);
}

class StockService {
  final Session session;
  StockService(this.session);

  Future<MovementResult> receive(ReceiptCommand c) => _write(
    _Change(
      MovementType.receipt,
      c.productId,
      c.quantity,
      c.requestId,
      c.reason,
    ),
  );

  Future<MovementResult> adjust(AdjustmentCommand c) => _write(
    _Change(
      MovementType.adjustment,
      c.productId,
      c.delta,
      c.requestId,
      c.reason,
    ),
  );

  MovementResult _result(StockMovement row) => MovementResult(
    id: row.id!,
    productId: row.productId,
    actorMembershipId: row.actorMembershipId,
    type: row.type,
    quantityDelta: row.quantityDelta,
    quantityBefore: row.quantityBefore,
    quantityAfter: row.quantityAfter,
    reason: row.reason,
    createdAt: row.createdAt.toUtc(),
  );

  Future<MovementResult?> _replay(
    Transaction tx,
    Authorization scope,
    UuidValue key,
    String fingerprint,
  ) async {
    final existing = await StockMovement.db.findFirstRow(
      session,
      transaction: tx,
      where: (m) =>
          m.workspaceId.equals(scope.workspaceId) &
          m.manualRequestId.equals(key),
    );
    if (existing == null) return null;
    if (existing.requestFingerprint != fingerprint) {
      _fail(
        'idempotencyConflict',
        'This request ID has already been used for another operation.',
      );
    }
    return _result(existing);
  }

  Future<MovementResult> _write(_Change change) async {
    try {
      return await session.db.transaction((tx) async {
        final scope = await Authorization.resolve(
          session,
          managerOnly: true,
          transaction: tx,
        );
        final key = change.validate();
        final fingerprint = change.fingerprint(scope.membershipId);
        final previous = await _replay(tx, scope, key, fingerprint);
        if (previous != null) return previous;

        final product = await Product.db.findFirstRow(
          session,
          transaction: tx,
          lockMode: LockMode.forUpdate,
          where: (p) =>
              p.workspaceId.equals(scope.workspaceId) &
              p.id.equals(change.productId),
        );
        if (product == null) _fail('notFound', 'Product not found.');

        // A duplicate may have committed while we waited for this row.
        // Replay before checking the current balance or archive flag.
        final committed = await _replay(tx, scope, key, fingerprint);
        if (committed != null) return committed;
        if (!product.isActive) {
          _fail(
            'inactiveProduct',
            'Archived products cannot receive stock changes.',
          );
        }
        final before = product.onHand;
        final after = before + change.delta;
        if (after < 0) {
          _fail('insufficientStock', 'The adjustment exceeds available stock.');
        }
        if (after > 1000000) {
          _fail('validation', 'Stock cannot exceed 1,000,000 units.');
        }
        final now = DateTime.now().toUtc();
        product
          ..onHand = after
          ..updatedAt = now;
        await Product.db.updateRow(
          session,
          product,
          columns: (p) => [p.onHand, p.updatedAt],
          transaction: tx,
        );
        final movement = await StockMovement.db.insertRow(
          session,
          StockMovement(
            workspaceId: scope.workspaceId,
            productId: product.id!,
            actorMembershipId: scope.membershipId,
            type: change.type,
            quantityBefore: before,
            quantityDelta: change.delta,
            quantityAfter: after,
            manualRequestId: key,
            requestFingerprint: fingerprint,
            reason: change.reason,
            createdAt: now,
          ),
          transaction: tx,
        );
        return _result(movement);
      });
    } on DatabaseQueryException catch (e) {
      if (e.code != '23505' || e.constraintName != 'movement_manual_request') {
        rethrow;
      }
      // Different products have independent row locks. Only the unique index
      // arbitrates that race. Never query the aborted PostgreSQL transaction.
      return session.db.transaction((tx) async {
        final scope = await Authorization.resolve(
          session,
          managerOnly: true,
          transaction: tx,
        );
        final original = await _replay(
          tx,
          scope,
          change.validate(),
          change.fingerprint(scope.membershipId),
        );
        return original ??
            _fail('conflict', 'Could not verify the earlier request.');
      });
    }
  }

  Future<MovementPage> history(MovementQuery query) async {
    final scope = await Authorization.resolve(session, managerOnly: true);
    final productId = query.productId;
    final start = query.from?.toUtc();
    final end = query.until?.toUtc();
    if (query.limit < 1 ||
        query.limit > 100 ||
        query.offset < 0 ||
        query.offset > 9007199254740991 ||
        (productId != null &&
            (productId <= 0 || productId > 9007199254740991)) ||
        (start != null &&
            end != null &&
            (!start.isBefore(end) ||
                end.difference(start) > const Duration(days: 90)))) {
      _fail(
        'validation',
        'Invalid history page or date range. Use at most 90 days for a date range.',
      );
    }
    final rows = await StockMovement.db.find(
      session,
      where: (m) {
        Expression filter = m.workspaceId.equals(scope.workspaceId);
        if (productId != null) filter = filter & m.productId.equals(productId);
        if (start != null) filter = filter & (m.createdAt >= start);
        if (end != null) filter = filter & (m.createdAt < end);
        return filter;
      },
      orderByList: (m) => [m.createdAt.desc(), m.id.desc()],
      offset: query.offset,
      limit: query.limit + 1,
    );
    return MovementPage(
      items: rows.take(query.limit).map(_result).toList(),
      hasMore: rows.length > query.limit,
    );
  }
}
