import '../generated/protocol.dart';

const indiaOffset = Duration(hours: 5, minutes: 30);

final _formula = RegExp(r'^[\s\x00-\x1f\u200B-\u200F\uFEFF]*[=+@\-＝＋＠－\t\r\n]');

String csvText(String value) {
  final safe = _formula.hasMatch(value) ? "'$value" : value;
  return '"${safe.replaceAll('"', '""')}"';
}

String salesCsv(List<SaleSummary> rows) {
  final csv = StringBuffer(
    'receipt_id,sold_at_utc,sold_at_ist,line_count,total,currency\r\n',
  );
  for (final sale in rows) {
    final utc = sale.soldAt.toUtc();
    final local = utc
        .add(indiaOffset)
        .toIso8601String()
        .replaceFirst('Z', '+05:30');
    final amount = sale.totalMinor;
    csv.write(
      [
        sale.id,
        csvText(utc.toIso8601String()),
        csvText(local),
        sale.lineCount,
        '${amount ~/ 100}.${(amount % 100).toString().padLeft(2, "0")}',
        csvText(sale.currencyCode),
      ].join(','),
    );
    csv.write('\r\n');
  }
  return csv.toString();
}
