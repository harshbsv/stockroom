import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockroom/features/reports/sales_report_view.dart';
import 'package:stockroom/features/reports/sales_report_view_model.dart';
import 'package:stockroom_client/stockroom_client.dart';
import 'fake_reports.dart';
import 'fake_sales.dart';

void main() {
  late FakeReport api;
  late SalesReportViewModel model;
  late List<String> files;
  setUp(() {
    api = FakeReport();
    files = [];
    model = SalesReportViewModel(
      fakeReports(api),
      (name, csv) => files.add('$name:$csv'),
      clock: () => DateTime.utc(2026, 12, 18, 18, 30),
    );
  });
  test(
    'Kolkata presets, custom validity, newest page wins, error and retry',
    () async {
      final wait = Completer<SalesReportPage>();
      api.fetch = (_) => wait.future;
      final pending = model.load();
      expect(model.loading, isTrue);
      expect((api.first, api.last), ('2026-12-13', '2026-12-19'));
      api.fetch = null;
      await model.preset(1);
      expect(api.first, api.last);
      wait.complete(api.sample(10));
      await pending;
      expect(model.data!.items.first.id, 1);
      await model.select(DateTime(2026), DateTime(2026, 4));
      expect(model.validation, isNotNull);
      await model.select(DateTime(2026, 2), DateTime(2026));
      expect(model.validation, isNotNull);
      await model.select(DateTime(2026), DateTime(2026, 3, 31));
      expect(model.validation, isNull);
      expect(api.first, '2026-01-01');
      api.fetch = (_) async => throw Exception();
      await model.load();
      expect(model.error, isNotNull);
      expect(model.data, isNull);
      api.fetch = null;
      await model.load(10);
      expect(model.error, isNull);
      expect(model.data!.items.single.id, 11);
      expect(model.data!.saleCount, 11);
      model.dispose();
    },
  );
  test(
    'export failure, retry, duplicate suppression and disposal during download',
    () async {
      await model.load(10);
      api.csv = () async =>
          throw ReportError(code: 'exportTooLarge', message: 'Narrow dates');
      await model.export();
      expect(model.exportError, 'Narrow dates');
      api.csv = null;
      await model.export();
      expect(files, ['stockroom-sales-2026-12-13_2026-12-19.csv:receipt_id']);
      final wait = Completer<String>();
      api.csv = () => wait.future;
      final pending = model.export();
      await model.export();
      expect(model.exporting, isTrue);
      expect(api.exports, 3);
      model.dispose();
      wait.complete('late');
      await pending;
      expect(files, hasLength(1));
      expect(model.data, isNull);
    },
  );
  test('revoked access clears data on export', () async {
    await model.load();
    api.csv = () async => throw AccessDenied(message: 'denied');
    await model.export();
    expect(model.data, isNull);
    expect(model.error, isNotNull);
    model.dispose();
  });
  for (final width in [360, 768, 1280, 1440]) {
    testWidgets('reports $width filters, pagination and empty state', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width.toDouble(), 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SalesReportView(
                repository: fakeReports(api),
                sales: fakeSales(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Table), width == 360 ? findsNothing : findsOneWidget);
      expect(find.text('₹11.11'), findsOneWidget);
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(api.first, api.last);
      await tester.tap(find.text('Custom dates'));
      await tester.pumpAndSettle();
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
      Navigator.of(tester.element(find.byType(DateRangePickerDialog))).pop(
        DateTimeRange(start: DateTime(2026, 1, 2), end: DateTime(2026, 1, 4)),
      );
      await tester.pumpAndSettle();
      expect((api.first, api.last), ("2026-01-02", "2026-01-04"));
      final next = find.byTooltip('Next page');
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('11–11 of 11'), findsOneWidget);
      expect(find.text('₹11.11'), findsOneWidget);
      api.fetch = (_) async => SalesReportPage(
        items: [],
        saleCount: 0,
        revenueMinor: '0',
        averageMinor: '0',
      );
      await tester.tap(find.text('Last 7 days'));
      await tester.pumpAndSettle();
      expect(find.text('No completed sales'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
