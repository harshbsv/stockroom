import 'dart:convert';
import 'package:uuid/uuid.dart';

/// Immutable wire intent plus a label for reviewing an unresolved operation.
class StockIntent {
  final String requestId, label, reason;
  final int productId, delta;
  final bool receipt;
  StockIntent({
    required this.productId,
    required this.label,
    required this.receipt,
    required this.delta,
    required this.reason,
    String? requestId,
  }) : requestId = requestId ?? const Uuid().v4();

  String encode() => jsonEncode({
    'id': requestId,
    'product': productId,
    'label': label,
    'receipt': receipt,
    'delta': delta,
    'reason': reason,
  });

  factory StockIntent.decode(String data) {
    final m = jsonDecode(data) as Map<String, dynamic>;
    return StockIntent(
      requestId: m['id'] as String,
      productId: m['product'] as int,
      label: m['label'] as String,
      receipt: m['receipt'] as bool,
      delta: m['delta'] as int,
      reason: m['reason'] as String,
    );
  }
}

/// One unresolved operation per API and membership in this tab. Never replace
/// an outstanding command. A late response may clear only its own entry.
class PendingStore {
  final String api;
  final _memory = <String, String>{};
  PendingStore(this.api);
  String _key(int member) => 'stockroom.v1.$api.$member';
  String? read(String key) => _memory[key];
  void write(String key, String value) => _memory[key] = value;
  void remove(String key) => _memory.remove(key);

  StockIntent? pending(int member) {
    final raw = read(_key(member));
    return raw == null ? null : StockIntent.decode(raw);
  }

  void save(int member, StockIntent intent) {
    final previous = pending(member);
    if (previous != null && previous.encode() != intent.encode()) {
      throw StateError('Another operation needs reconciliation.');
    }
    write(_key(member), intent.encode());
  }

  void clear(int member, String requestId) {
    if (pending(member)?.requestId == requestId) remove(_key(member));
  }
}

PendingStore createPendingStore(String api) => PendingStore(api);
