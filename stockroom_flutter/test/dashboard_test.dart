import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:stockroom/features/dashboard/dashboard_repository.dart';
import 'package:stockroom/features/dashboard/dashboard_view_model.dart';
import 'package:stockroom/features/dashboard/revenue_chart.dart';
import 'package:stockroom/features/products/product_list.dart';
import 'package:stockroom/features/session/auth_repository.dart';
import 'package:stockroom/main.dart';
import 'package:stockroom_client/stockroom_client.dart'
    show DashboardError, AccessDenied;
import 'fake_dashboard.dart';
import 'fake_reports.dart';
import 'fake_inventory.dart';
import 'fake_products.dart';
import 'fake_sales.dart';
import 'widget_test.dart' show FakeAuth;

class LongWorkspace extends FakeAuth {
  @override
  Future<Member> currentMember() async =>
      (id: 1, workspace: 'Cedar and Finch ' * 6, role: role);
}

void main() {
  late FakeDashboard api;
  setUp(() => api = FakeDashboard());
  test('repository preserves response and translates typed failures', () async {
    final repo = fakeDashboard(api);
    expect((await repo.summary()).finances!.inventoryValueMinor, '7500');
    api.fetch = () async =>
        throw DashboardError(code: 'overflow', message: 'Too large');
    await expectLater(
      repo.summary(),
      throwsA(
        isA<DashboardFailure>().having(
          (e) => e.message,
          'message',
          'Too large',
        ),
      ),
    );
    api.fetch = () async => throw AccessDenied(message: 'denied');
    await expectLater(repo.summary(), throwsA(isA<DashboardFailure>()));
  });
  test(
    'loading, refresh, stale success, recoverable failure and disposal',
    () async {
      final vm = DashboardViewModel(fakeDashboard(api), manager: true);
      final stale = Completer<DashboardSummary>();
      api.fetch = () => stale.future;
      final first = vm.refresh();
      expect(vm.loading, isTrue);
      api.fetch = () async => snapshot(count: 5);
      await vm.refresh();
      stale.complete(snapshot(count: 2));
      await first;
      expect(vm.data!.sales, 5);
      expect(vm.loading, isFalse);
      api.fetch = () async => throw TimeoutException('offline');
      await vm.refresh();
      expect(vm.error, isNotNull);
      expect(vm.data, isNull);
      api.fetch = null;
      await vm.refresh();
      expect(vm.error, isNull);
      expect(vm.data!.finances!.inventory, BigInt.from(7500));
      final last = vm.refresh();
      vm.dispose();
      await last;
      expect(vm.data, isNull);
    },
  );
  test(
    'exact Indian currency grouping including paise above web integer limit',
    () {
      expect(formatPaise(BigInt.zero), '₹0.00');
      expect(formatPaise(BigInt.one), '₹0.01');
      expect(formatPaise(BigInt.from(12345678)), '₹1,23,456.78');
      expect(
        formatPaise(BigInt.parse('9100000000000001')),
        '₹9,10,00,00,00,00,000.01',
      );
    },
  );
  testWidgets('empty and zero charts include exact accessible daily values', (
    t,
  ) async {
    Future<void> draw(List<RevenuePoint> points) =>
        t.pumpWidget(MaterialApp(home: Scaffold(body: RevenueChart(points))));
    await draw([]);
    expect(find.text('No daily revenue data available.'), findsOneWidget);
    await draw([
      for (var i = 12; i <= 18; i++) (date: '2026-12-$i', paise: BigInt.zero),
    ]);
    expect(find.text('₹0.00'), findsNWidgets(7));
    expect(find.bySemanticsLabel('18 Dec 2026, revenue ₹0.00'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  Future<FakeAuth> launch(
    WidgetTester t, {
    String role = 'manager',
    int width = 1440,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width.toDouble(), 900);
    addTearDown(t.view.reset);
    final auth = LongWorkspace()
      ..role = role
      ..changes.value = 'user';
    await t.pumpWidget(
      StockroomApp(
        repository: auth,
        reports: fakeReports(),
        dashboard: fakeDashboard(api),
        inventory: fakeInventory(),
        products: FakeProducts()..stock = 5,
        sales: fakeSales(),
      ),
    );
    await t.pumpAndSettle();
    return auth;
  }

  for (final width in [360, 768, 1280, 1440]) {
    for (final role in ['manager', 'staff']) {
      testWidgets(
        '$role overview at $width with long workspace and large amounts',
        (t) async {
          api.fetch = () async => snapshot(amount: '9100000000000001');
          await launch(t, role: role, width: width);
          final expected = role == 'manager' ? findsOneWidget : findsNothing;
          expect(find.text("Today's revenue"), expected);
          expect(find.byType(RevenueChart), expected);
          expect(find.text('Current inventory value'), expected);
          expect(find.text("Today's sales"), findsOneWidget);
          expect(find.text('Low-stock alerts'), findsOneWidget);
          expect(find.text('Receipt #12'), findsOneWidget);
          expect(t.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('manual retry, refresh and sign out clear protected data', (
    t,
  ) async {
    api.fetch = () async => throw TimeoutException('offline');
    await launch(t);
    api.fetch = null;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.byType(RevenueChart), findsOneWidget);
    await t.tap(find.byTooltip('Refresh overview'));
    await t.pumpAndSettle();
    expect(api.calls, 3);
    await t.tap(find.byTooltip('Account menu'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sign out'));
    await t.pumpAndSettle();
    expect(find.byType(RevenueChart), findsNothing);
    expect(find.text('₹75.00'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
  });
  testWidgets(
    'staff can inspect snapshot receipt and open alert SKU in Products',
    (t) async {
      await launch(t, role: 'staff');
      await t.tap(find.text('Receipt #12'));
      await t.pumpAndSettle();
      expect(find.text('Original tote'), findsOneWidget);
      await t.tap(find.byType(CloseButton));
      await t.pumpAndSettle();
      await t.tap(find.text('Canvas tote'));
      await t.pumpAndSettle();
      expect(
        t.widget<ProductList>(find.byType(ProductList)).initialQuery,
        'ACC-1',
      );
      expect(
        t.widget<TextField>(find.byType(TextField).first).controller!.text,
        'ACC-1',
      );
    },
  );
  testWidgets('confirmed sale followed by Overview fetches a fresh summary', (
    t,
  ) async {
    var sold = false;
    api.fetch = () async => snapshot(count: sold ? 2 : 1);
    await launch(t);
    Future<void> tap(Finder target) async {
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap(find.widgetWithText(ListTile, 'Sales'));
    await tap(find.text('Add product'));
    await tap(find.text('Canvas tote'));
    await tap(find.text('Review sale'));
    await tap(find.text('Confirm sale'));
    expect(find.text('Original tote'), findsOneWidget);
    sold = true;
    await tap(find.widgetWithText(ListTile, 'Overview'));
    expect(api.calls, 2);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets(
    'empty operational sections and tab focus under keyboard navigation',
    (t) async {
      api.fetch = () async => snapshot(count: 0, amount: '0')
        ..lowStockCount = 0
        ..lowStockProducts = []
        ..recentSales = [];
      await launch(t);
      expect(find.text('No sales recorded yet.'), findsOneWidget);
      expect(find.textContaining('No products at or below'), findsOneWidget);
      expect(find.text('No revenue recorded in this period.'), findsOneWidget);
      final refresh = find.byTooltip('Refresh overview');
      for (var i = 0; i < 15; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        if (FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<IconButton>()
                ?.tooltip ==
            'Refresh overview') {
          break;
        }
      }
      expect(refresh, findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(api.calls, 2);
    },
  );
  testWidgets('fresh staff session cannot retain manager financial state', (
    t,
  ) async {
    final auth = await launch(t);
    expect(find.byType(RevenueChart), findsOneWidget);
    auth
      ..role = 'staff'
      ..changes.value = 'another-user';
    await t.pumpAndSettle();
    expect(find.byType(RevenueChart), findsNothing);
    expect(find.text('₹75.00'), findsNothing);
    expect(find.text('Recent sales'), findsOneWidget);
  });
}
