import 'fake_dashboard.dart';
import 'fake_reports.dart';
import 'fake_sales.dart';
import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockroom/core/design.dart';
import 'package:stockroom/core/states.dart';
import 'package:stockroom/features/inventory/inventory_history_view_model.dart';
import 'package:stockroom/features/inventory/inventory_view.dart';
import 'package:stockroom/features/inventory/stock_form_view_model.dart';
import 'package:stockroom/main.dart';
import 'fake_inventory.dart';
import 'fake_products.dart';
import 'widget_test.dart' show FakeAuth;

void main() {
  late FakeStock stock;
  late FakeProducts products;
  setUp(() {
    stock = FakeStock();
    products = FakeProducts();
  });
  test('a second form cannot replace an unresolved operation', () async {
    final repo = fakeInventory(stock);
    stock.offline = true;
    final first = StockReceiptViewModel(repo, products, 1)
      ..edit(product: sample(), amount: '2');
    addTearDown(first.dispose);
    await first.submit();
    final second = StockReceiptViewModel(repo, products, 1)
      ..edit(product: sample(), amount: '8');
    addTearDown(second.dispose);
    await second.submit();
    expect(second.message, contains('Nothing was sent'));
    expect(stock.receipts, hasLength(1));
    expect(repo.store.pending(1)!.delta, 2);
  });
  testWidgets('staff cannot enter Inventory by URL', (t) async {
    final auth = FakeAuth()
      ..role = 'staff'
      ..changes.value = 'staff';
    await t.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      StockroomApp(
        reports: fakeReports(),
        dashboard: fakeDashboard(),
        sales: fakeSales(),
        repository: auth,
        inventory: fakeInventory(stock),
        products: products,
      ),
    );
    await t.pumpAndSettle();
    await t
        .widget<MaterialApp>(find.byType(MaterialApp))
        .routerDelegate!
        .setNewRoutePath('/inventory');
    await t.pumpAndSettle();
    expect(find.text('Inventory'), findsNothing);
    expect(find.text('Receive stock'), findsNothing);
    expect(find.text('Products'), findsWidgets);
    expect(stock.query, isNull);
  });
  test(
    'filters use inclusive India dates, reset pages and resolve labels',
    () async {
      stock
        ..more = true
        ..record(4, 'Delivery');
      final vm = InventoryHistoryViewModel(fakeInventory(stock), products);
      addTearDown(vm.dispose);
      final loading = vm.load(offset: 10);
      expect(vm.rows, isNull);
      await loading;
      expect(stock.query!.offset, 10);
      expect(vm.hasMore, isTrue);
      expect(vm.rows!.single.product.sku, 'ACC-1');
      await vm.selectProduct(sample());
      await vm.dates(DateTime(2026, 2, 1), DateTime(2026, 2, 2));
      expect(stock.query!.productId, 1);
      expect(stock.query!.offset, 0);
      expect(stock.query!.from, DateTime.utc(2026, 1, 31, 18, 30));
      expect(stock.query!.until, DateTime.utc(2026, 2, 2, 18, 30));
    },
  );
  test(
    'receipt validates and suppresses duplicate pending and completed taps',
    () async {
      final vm = StockReceiptViewModel(fakeInventory(stock), products, 1);
      addTearDown(vm.dispose);
      for (final invalid in ['-1', '0', '1.5', '100001']) {
        vm.edit(product: sample(), amount: invalid);
        await vm.submit();
        expect(vm.message, isNotNull);
      }
      expect(stock.receipts, isEmpty);
      stock.gate = Completer();
      vm.edit(amount: '8');
      expect(vm.preview, 8);
      final sending = vm.submit();
      await vm.submit();
      expect(vm.state, StockState.sending);
      stock.gate!.complete();
      await sending;
      await vm.submit();
      expect(vm.state, StockState.confirmed);
      expect(stock.receipts, hasLength(1));
      expect(stock.receipts.single.reason, isNull);
    },
  );
  test(
    'lost response survives reconstruction, replays identically and reads latest stock',
    () async {
      final repo = fakeInventory(stock);
      stock.offline = true;
      final vm = StockReceiptViewModel(repo, products, 1)
        ..edit(product: sample(), amount: '5', reason: ' Delivery ');
      await vm.submit();
      expect(vm.state, StockState.unknown);
      vm.dispose();
      expect(repo.store.pending(2), isNull);
      final retry = StockReceiptViewModel(
        repo,
        products,
        1,
        pending: repo.store.pending(1),
      );
      addTearDown(retry.dispose);
      retry.edit(amount: '10', reason: 'Changed');
      stock.offline = false;
      products.stock = 11;
      await retry.submit();
      expect(stock.receipts.last.toJson(), stock.receipts.first.toJson());
      expect(stock.receipts.last.reason, 'Delivery');
      expect(stock.movements, hasLength(1));
      expect(retry.result!.quantityAfter, 5);
      expect(retry.product!.onHand, 11);
      expect(repo.store.pending(1), isNull);
    },
  );
  test(
    'signed adjustments require reason, surface rejection and allow correction',
    () async {
      final repo = fakeInventory(stock);
      final vm = StockAdjustmentViewModel(repo, products, 1)
        ..edit(product: sample(), amount: '0');
      addTearDown(vm.dispose);
      await vm.submit();
      expect(vm.message, contains('nonzero'));
      vm.edit(amount: '-2', reason: ' ');
      await vm.submit();
      expect(vm.message, contains('reason'));
      vm.edit(reason: 'Damage');
      await vm.submit();
      expect(vm.state, StockState.rejected);
      expect(vm.message, 'Insufficient stock');
      expect(repo.store.pending(1), isNull);
      vm.edit(amount: '+4');
      await vm.submit();
      expect(vm.result!.quantityAfter, 4);
      final subtract = StockAdjustmentViewModel(repo, products, 1)
        ..edit(product: sample(stock: 4), amount: '-2', reason: 'Damage');
      addTearDown(subtract.dispose);
      await subtract.submit();
      expect(subtract.result!.quantityAfter, 2);
    },
  );
  for (final width in [360, 768, 1280, 1440]) {
    testWidgets('history and receipt at $width px', (t) async {
      await t.binding.setSurfaceSize(Size(width.toDouble(), 800));
      addTearDown(() => t.binding.setSurfaceSize(null));
      stock.offline = true;
      await t.pumpWidget(
        MaterialApp(
          theme: Design.theme,
          home: Scaffold(
            body: ListView(
              children: [
                InventoryView(
                  inventory: fakeInventory(stock),
                  products: products,
                  member: 1,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(LoadingState), findsOneWidget);
      await t.pumpAndSettle();
      stock.offline = false;
      Future<void> tap(String label) async {
        await t.tap(find.text(label).last);
        await t.pumpAndSettle();
      }

      await tap('Retry');
      expect(find.text('No movements found'), findsOneWidget);
      await tap('Receive stock');
      await tap('Select product');
      await tap('Canvas tote');
      await t.enterText(find.byKey(const ValueKey('units')), '7');
      await t.pumpAndSettle();
      expect(find.text('Preview: 0 to 7 units'), findsOneWidget);
      products.stock = 7;
      await tap('Receive stock');
      expect(find.textContaining('Current stock: 7'), findsOneWidget);
      await tap('Done');
      expect(find.text('+7'), findsOneWidget);
      expect(find.text('ACC-1'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets(
    'manager changes stock, catalog reloads and session loss dismisses form',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1440, 900);
      addTearDown(t.view.reset);
      final auth = FakeAuth()..changes.value = 'manager';
      await t.pumpWidget(
        StockroomApp(
          reports: fakeReports(),
          dashboard: fakeDashboard(),
          sales: fakeSales(),
          repository: auth,
          inventory: fakeInventory(stock),
          products: products,
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(String s) async {
        await t.tap(
          s == 'Inventory' || s == 'Products'
              ? find.widgetWithText(ListTile, s)
              : find.text(s).last,
        );
        await t.pumpAndSettle();
      }

      await tap('Products');
      await tap('Inventory');
      await tap('Adjust stock');
      await tap('Select product');
      await tap('Canvas tote');
      await t.enterText(find.byKey(const ValueKey('units')), '+17');
      await t.enterText(find.byKey(const ValueKey('reason')), 'Count');
      products.stock = 17;
      await tap('Adjust stock');
      await tap('Done');
      expect(find.text('+17'), findsOneWidget);
      await tap('Products');
      expect(find.text('17'), findsOneWidget);
      await tap('Inventory');
      await tap('Receive stock');
      auth.changes.value = null;
      await t.pumpAndSettle();
      expect(find.text('Select product'), findsNothing);
      expect(find.text('Sign in'), findsOneWidget);
    },
  );
}
