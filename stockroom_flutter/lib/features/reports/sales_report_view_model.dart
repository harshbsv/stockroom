import 'package:flutter/foundation.dart';
import '../inventory/inventory_history_view_model.dart' show indiaOffset;
import 'reports_repository.dart';

String businessDate(DateTime date) => date.toIso8601String().substring(0, 10);
DateTime calendarDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);

class SalesReportViewModel extends ChangeNotifier {
  final ReportsRepository repository;
  final void Function(String, String) download;
  final DateTime Function() clock;
  SalesReportViewModel(
    this.repository,
    this.download, {
    this.clock = DateTime.now,
  });
  DateTime get today => calendarDay(clock().toUtc().add(indiaOffset));
  late DateTime end = today;
  late DateTime start = end.subtract(const Duration(days: 6));
  SalesReportPage? data;
  int offset = 0;
  bool loading = false, exporting = false;
  String? error, exportError, validation;
  int _revision = 0;
  bool _disposed = false;

  Future<void> preset(int days) {
    final now = today;
    return select(now.subtract(Duration(days: days - 1)), now);
  }

  Future<void> select(DateTime first, DateTime last) async {
    if (_disposed || exporting) return;
    final from = calendarDay(first), to = calendarDay(last);
    if (from.year < 1970 ||
        to.isBefore(from) ||
        to.difference(from).inDays >= 90) {
      validation = 'Choose 1 to 90 days in date order.';
      notifyListeners();
      return;
    }
    start = from;
    end = to;
    await load();
  }

  Future<void> load([int next = 0]) async {
    if (_disposed || exporting) return;
    final revision = ++_revision;
    loading = true;
    offset = next;
    data = null;
    error = validation = exportError = null;
    notifyListeners();
    try {
      final result = await repository.sales(
        businessDate(start),
        businessDate(end),
        next,
      );
      if (revision == _revision) data = result;
    } on ReportFailure catch (e) {
      if (revision == _revision) error = e.message;
    } finally {
      if (revision == _revision) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> export() async {
    if (_disposed || exporting || loading || data == null) return;
    final revision = _revision;
    final first = businessDate(start), last = businessDate(end);
    exporting = true;
    exportError = null;
    notifyListeners();
    try {
      final csv = await repository.exportSales(first, last);
      if (revision == _revision) {
        download('stockroom-sales-${first}_$last.csv', csv);
      }
    } on ReportFailure catch (e) {
      if (revision != _revision) return;
      if (e.denied) {
        data = null;
        error = e.message;
      } else {
        exportError = e.message;
      }
    } on UnsupportedError {
      exportError = 'CSV downloads are available on Stockroom Web.';
    } catch (_) {
      exportError =
          'Could not start download. Check browser settings and retry.';
    } finally {
      if (revision == _revision) {
        exporting = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    data = null;
    super.dispose();
  }
}
