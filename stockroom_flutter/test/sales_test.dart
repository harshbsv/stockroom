import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockroom/core/design.dart';
import 'package:stockroom/features/sales/cart_view_model.dart';
import 'package:stockroom/features/sales/sales_history_view_model.dart';
import 'package:stockroom/features/sales/sale_details_view_model.dart';
import 'package:stockroom/features/sales/sales_view.dart';
import 'package:stockroom/features/sales/receipt.dart';
import 'package:stockroom_client/stockroom_client.dart';
import 'fake_products.dart';
import 'fake_sales.dart';

void main() {
  late FakeSale api;
  late FakeProducts catalog;
  late CartViewModel vm;
  setUp(() {
    api = FakeSale();
    catalog = FakeProducts()..stock = 5;
    vm = CartViewModel(fakeSales(api), catalog, 7);
  });
  tearDown(() => vm.dispose());
  test(
    'merge and remove, integer paise, stock and quantity validation',
    () async {
      final p = sample(stock: 5)..sellingPriceMinor = 199;
      vm
        ..add(p)
        ..add(p)
        ..quantity(1, 3);
      expect(vm.rows.single.quantity, 3);
      expect(vm.total, 597);
      for (final invalid in ['0', '-1', '1.5', '100001', '1e2']) {
        expect(vm.quantityError(invalid), isNotNull);
      }
      vm.quantity(1, 6);
      await vm.confirm();
      expect(api.calls, isEmpty);
      expect(vm.validation, contains('only 5'));
      vm.remove(1);
      expect(vm.total, 0);
      vm.add(sample());
      expect(vm.rows, isEmpty);
    },
  );
  test('cart distinct product and aggregate bounds', () {
    for (var i = 1; i <= 51; i++) {
      vm.add(sample(id: i, stock: 100000)..sellingPriceMinor = 100000000);
    }
    expect(vm.rows, hasLength(50));
    vm.quantity(1, 100000);
    expect(vm.validation, contains('total'));
  });
  test('sending freezes intent and prevents double submission', () async {
    final gate = Completer<SaleDetails>();
    api.submit = (_) => gate.future;
    vm.add(sample(stock: 5));
    final pending = vm.confirm();
    expect(vm.busy, isTrue);
    vm.remove(1);
    await vm.confirm();
    expect(vm.rows, hasLength(1));
    gate.complete(api.receipt);
    await pending;
    expect(vm.busy, isFalse);
    expect(api.calls, hasLength(1));
    expect(vm.rows, isEmpty);
    expect(vm.receipt!.id, 12);
    expect(vm.sales.pending(7), isNull);
  });
  test('stale quote refreshes but requires a second confirmation', () async {
    vm.add(sample(stock: 5)..sellingPriceMinor = 123);
    api.submit = (_) async =>
        throw SaleError(code: 'stalePrice', message: 'Price changed');
    await vm.confirm();
    expect(vm.total, 19999);
    expect(vm.message, contains('Price changed'));
    expect(api.calls, hasLength(1));
    expect(vm.uncertain, isFalse);
    api.submit = null;
    await vm.confirm();
    expect(api.calls.last.requestId, isNot(api.calls.first.requestId));
    expect(api.calls.last.lines.single.expectedUnitPriceMinor, 19999);
  });
  test('insufficient stock preserves quantity for correction', () async {
    vm
      ..add(sample(stock: 5))
      ..quantity(1, 4);
    catalog.stock = 2;
    api.submit = (_) async =>
        throw SaleError(code: 'insufficientStock', message: 'Not enough stock');
    await vm.confirm();
    expect(vm.rows.single.quantity, 4);
    expect(vm.validation, contains('only 2'));
    expect(vm.message, contains('Not enough stock'));
  });
  test(
    'uncertain intent survives reconstruction and cannot be replaced',
    () async {
      api.submit = (_) async => throw TimeoutException('lost');
      final other = CartViewModel(vm.sales, catalog, 7)
        ..add(sample(id: 2, stock: 1));
      addTearDown(other.dispose);
      vm.add(sample(stock: 5));
      await vm.confirm();
      expect(vm.uncertain, isTrue);
      expect(vm.sales.pending(8), isNull);
      expect(vm.sales.pending(7), isNot(contains('unitCost')));
      await other.confirm();
      expect(api.calls, hasLength(1));
      final retry = CartViewModel(vm.sales, catalog, 7);
      addTearDown(retry.dispose);
      retry
        ..quantity(1, 2)
        ..remove(1);
      expect(retry.rows.single.quantity, 1);
      api.submit = null;
      await retry.confirm();
      expect(api.calls.first.toJson(), api.calls.last.toJson());
      expect(retry.receipt!.id, 12);
      expect(vm.sales.pending(7), isNull);
    },
  );
  test(
    'history and detail use bounded pages, IST dates and snapshots',
    () async {
      final history = SalesHistoryViewModel(vm.sales);
      final detail = SaleDetailsViewModel(vm.sales, 12);
      addTearDown(history.dispose);
      addTearDown(detail.dispose);
      await history.load(offset: 10);
      expect(api.query!.offset, 10);
      expect(api.query!.limit, 10);
      await history.dates(DateTime(2026, 12, 1), DateTime(2026, 12, 2));
      expect(api.query!.from, DateTime.utc(2026, 11, 30, 18, 30));
      expect(api.query!.until, DateTime.utc(2026, 12, 2, 18, 30));
      expect(api.query!.offset, 0);
      await detail.load();
      expect(detail.details!.lines.single.skuSnapshot, 'OLD');
    },
  );
  test('a later denial cannot resolve an earlier timeout', () async {
    vm.add(sample(stock: 5));
    api.submit = (_) async => throw TimeoutException('lost');
    await vm.confirm();
    api.submit = (_) async => throw AccessDenied(message: 'Denied');
    await vm.confirm();
    expect(vm.uncertain, isTrue);
    expect(vm.sales.pending(7), isNotNull);
    expect(api.calls.first.requestId, api.calls.last.requestId);
  });
  test(
    'history ignores stale pages after filter change and retries load errors',
    () async {
      final history = SalesHistoryViewModel(vm.sales);
      addTearDown(history.dispose);
      final latePage = Completer<SalePage>();
      api.readPage = (q) => latePage.future;
      final loading = history.load(offset: 10);
      expect(history.page, isNull);
      api.readPage = (_) async => throw TimeoutException('unavailable');
      await history.dates(null, null);
      expect(history.error, isNotNull);
      api.readPage = null;
      await history.load();
      latePage.complete(SalePage(items: [], hasMore: true));
      await loading;
      expect(history.page!.hasMore, isFalse);
      expect(history.error, isNull);
      expect(history.offset, 0);
    },
  );
  test('historical receipt read recovers from typed error', () async {
    final model = SaleDetailsViewModel(vm.sales, 12);
    addTearDown(model.dispose);
    api.unavailable = true;
    await model.load();
    expect(model.error, 'Sale not found.');
    expect(model.details, isNull);
    api.unavailable = false;
    await model.load();
    expect(model.details!.totalMinor, 19999);
    expect(model.error, isNull);
  });
  for (final width in [360, 768, 1280, 1440]) {
    testWidgets('sale and immutable receipt at $width', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width.toDouble(), 900);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: Design.theme,
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [SalesView(cart: vm)],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(String label) async {
        await t.tap(find.text(label).last);
        await t.pumpAndSettle();
      }

      await tap('Add product');
      await tap('Canvas tote');
      await tap('Review sale');
      expect(api.calls, isEmpty);
      await tap('Cancel');
      await tap('Review sale');
      await tap('Confirm sale');
      expect(find.byType(Receipt), findsOneWidget);
      expect(find.text('Original tote'), findsOneWidget);
      expect(find.text('Total  ₹199.99'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
