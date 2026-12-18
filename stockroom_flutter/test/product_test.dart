import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockroom/core/design.dart';
import 'package:stockroom/features/products/product_form.dart';
import 'package:stockroom/features/products/product_form_view_model.dart';
import 'package:stockroom/features/products/product_list.dart';
import 'package:stockroom/features/products/product_list_view_model.dart';
import 'package:stockroom/features/products/product_repository.dart';
import 'fake_products.dart';

class DelayedProducts extends FakeProducts {
  final requests = <String, Completer<ProductPage>>{};
  @override
  Future<ProductPage> list(
    String query,
    ProductCategory? category,
    ProductStatus status,
    int offset,
    int limit,
  ) => (requests[query] = Completer<ProductPage>()).future;
}

void main() {
  test('integer-only paise parsing and limits', () {
    expect(parsePaise('0.01'), 1);
    expect(parsePaise('19.9'), 1990);
    expect(parsePaise('1000000.00'), 100000000);
    expect(rupees(1005), '10.05');
    for (final text in ['1.001', '-2', '1e3', '1000000.01', 'NaN', '']) {
      expect(parsePaise(text), isNull);
    }
  });

  testWidgets('debounces, suppresses stale results and ignores disposal', (
    tester,
  ) async {
    final repo = DelayedProducts();
    final model = ProductListViewModel(repo);
    final first = model.load();
    model.search('ca');
    model.search('canvas');
    await tester.pump(const Duration(milliseconds: 301));
    expect(repo.requests.keys, ['', 'canvas']);
    repo.requests['canvas']!.complete(ProductPage(items: [sample()], total: 1));
    await tester.pump();
    repo.requests['']!.complete(ProductPage(items: [], total: 0));
    await first;
    expect(model.page!.total, 1);
    final last = model.load();
    model.dispose();
    repo.requests['canvas']!.complete(ProductPage(items: [], total: 0));
    await last;
  });

  test('list and form recover from failed requests', () async {
    final repo = FakeProducts()..fail = true;
    final list = ProductListViewModel(repo);
    final form = ProductFormViewModel(repo, null);
    addTearDown(list.dispose);
    addTearDown(form.dispose);
    expect(list.busy, isTrue);
    await list.load();
    expect(list.error, 'Offline');
    final input = ProductInput(
      sku: 'ABC',
      name: 'Pen',
      unitCostMinor: 25,
      sellingPriceMinor: 50,
      reorderThreshold: 2,
    );
    expect(await form.submit(input), isFalse);
    expect(form.error, 'Duplicate SKU');
    repo.fail = false;
    await list.load();
    expect(list.page!.items.single.onHand, 0);
    expect(await form.submit(input), isTrue);
    expect(form.error, isNull);
    expect(form.busy, isFalse);
  });

  for (final width in [360, 768, 1280, 1440]) {
    for (final manager in [true, false]) {
      testWidgets('catalog $width manager=$manager', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width.toDouble(), 900);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: Design.theme,
            home: Scaffold(
              body: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: width >= 1024
                      ? 148
                      : width >= 600
                      ? 68
                      : 16,
                ),
                children: [
                  ProductList(repository: FakeProducts(), manager: manager),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Canvas tote'), findsOneWidget);
        expect(find.text('Out of stock'), findsOneWidget);
        expect(
          find.textContaining('Unit cost'),
          manager ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Add product'),
          manager ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(DataTable),
          width >= 1024 ? findsOneWidget : findsNothing,
        );
      });
    }
  }

  testWidgets('form rejects fractional paise and saves normalized fields', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 900);
    addTearDown(tester.view.reset);
    final repo = FakeProducts();
    await tester.pumpWidget(
      MaterialApp(
        theme: Design.theme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => ProductForm(repository: repo),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    for (final (index, text) in [
      'Notebook',
      ' abc ',
      '19.999',
      '25.50',
    ].indexed) {
      await tester.enterText(fields.at(index), text);
    }
    await tester.tap(find.text('Create product'));
    await tester.pumpAndSettle();
    expect(repo.saved, isNull);
    await tester.enterText(fields.at(2), '19.99');
    await tester.ensureVisible(find.text('Create product'));
    await tester.tap(find.text('Create product'));
    await tester.pumpAndSettle();
    expect(repo.saved!.sku, 'ABC');
    expect(repo.saved!.unitCostMinor, 1999);
    expect(repo.saved!.sellingPriceMinor, 2550);
  });
  testWidgets(
    'edit preloads the current product and archive requires confirmation',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 900);
      addTearDown(tester.view.reset);
      final repo = FakeProducts();
      await tester.pumpWidget(
        MaterialApp(
          theme: Design.theme,
          home: Scaffold(
            body: ListView(
              children: [ProductList(repository: repo, manager: true)],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final menu = find.byTooltip('Actions for ACC-1');
      await tap(menu);
      await tap(find.text('Edit'));
      expect(find.text('125.00'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Travel tote');
      await tap(find.text('Save changes'));
      expect(repo.saved!.name, 'Travel tote');
      await tap(menu);
      await tap(find.text('Archive'));
      await tap(find.text('Cancel'));
      expect(repo.archived, isNull);
      await tap(menu);
      await tap(find.text('Archive'));
      await tap(find.widgetWithText(FilledButton, 'Archive'));
      expect(repo.archived, 1);
    },
  );
}
