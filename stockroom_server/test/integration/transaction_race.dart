import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:stockroom_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

// Hold the target row(s) until PostgreSQL reports both independent
// sessions waiting. This proves overlap even on a slow worker.
Future<List<Object>> raceOnProduct(
  TestSessionBuilder sessions,
  int product,
  Future<Object> Function() a,
  Future<Object> Function() b, {
  bool gateInserts = false,
}) async {
  final gate = sessions.build();
  late Future<List<Object>> results;
  await gate.db.transaction((tx) async {
    if (gateInserts) {
      await gate.db.unsafeSimpleQuery(
        'SELECT pg_advisory_xact_lock(82461)',
        transaction: tx,
      );
    } else {
      await Product.db.findById(
        gate,
        product,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
    }
    final start = Completer<void>();
    Future<Object> run(Future<Object> Function() operation) async {
      await start.future;
      try {
        return await operation();
      } on StockError catch (e) {
        return e;
      } on SaleError catch (e) {
        return e;
      } on ProductError catch (e) {
        return e;
      }
    }

    results = Future.wait([run(a), run(b)]);
    start.complete();
    for (var i = 0; i < 300; i++) {
      final waits = await sessions.build().db.unsafeSimpleQuery(
        "SELECT count(*) FROM pg_stat_activity WHERE datname=current_database() AND wait_event_type='Lock'",
      );
      if (int.parse(waits.single.first.toString()) >= 2) return;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('Expected two independent blocked database sessions.');
  });
  return results;
}
